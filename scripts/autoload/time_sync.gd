extends Node
## Trusted clock for everything that pays out by time (daily gift, missions,
## spin wheel, online chest, calendar events).
##
## On start (and every 10 minutes) it asks a few well-known HTTPS servers for
## their time with a light HEAD request and reads the standard "Date" header.
## No account, no backend of our own, nothing personal is sent.
##
##   TimeSync.now()        -> unix seconds we trust (server time when known)
##   TimeSync.today()      -> "YYYY-MM-DD" of now() (UTC)
##   TimeSync.trusted      -> true once a server answered this session
##   TimeSync.online       -> last request reached a server
##
## Offline the game still works: now() falls back to the phone clock, but it
## never goes BACK before the newest time we have ever seen (saved to disk),
## so winding the phone clock back cannot replay a reward. Turning the clock
## forward while offline is limited by the same rule the moment the phone is
## online again (rewards claimed "in the future" simply wait).

signal synced(ok: bool)

const HOSTS := ["https://www.google.com", "https://www.cloudflare.com", "https://myket.ir", "https://www.apple.com"]
const RESYNC := 600.0
const SAVE := "user://time.cfg"

var trusted := false
var online := false
var _offset := 0.0                 # server - device, seconds
var _max_seen := 0.0               # newest trusted time ever seen
var _http: HTTPRequest
var _host_i := 0
var _t := 0.0
var _busy := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cf := ConfigFile.new()
	if cf.load(SAVE) == OK:
		_max_seen = float(cf.get_value("t", "max_seen", 0.0))
		_offset = float(cf.get_value("t", "offset", 0.0))
	_http = HTTPRequest.new()
	_http.timeout = 6.0
	_http.request_completed.connect(_on_done)
	add_child(_http)
	sync()


func _process(delta: float) -> void:
	_t += delta
	if _t >= RESYNC:
		_t = 0.0
		sync()


func sync() -> void:
	if _busy or OS.has_feature("headless_tests"):
		return
	_busy = true
	_host_i = 0
	_ask()


func _ask() -> void:
	if _http.request(HOSTS[_host_i], PackedStringArray(), HTTPClient.METHOD_HEAD) != OK:
		_next()


func _next() -> void:
	_host_i += 1
	if _host_i >= HOSTS.size():
		_busy = false
		online = false
		synced.emit(false)
		return
	_ask()


func _on_done(result: int, _code: int, headers: PackedStringArray, _body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		_next()
		return
	for h in headers:
		if h.to_lower().begins_with("date:"):
			var ts := parse_http_date(h.substr(5).strip_edges())
			if ts > 0:
				_offset = float(ts) - Time.get_unix_time_from_system()
				trusted = true
				online = true
				_busy = false
				_remember(float(ts))
				synced.emit(true)
				return
	_next()


func _remember(ts: float) -> void:
	if ts <= _max_seen:
		return
	_max_seen = ts
	var cf := ConfigFile.new()
	cf.set_value("t", "max_seen", _max_seen)
	cf.set_value("t", "offset", _offset)
	cf.save(SAVE)


## Trusted unix time. Never earlier than the newest time ever seen.
func now() -> float:
	var t := Time.get_unix_time_from_system() + _offset
	return maxf(t, _max_seen)


func today() -> String:
	return Time.get_date_string_from_unix_time(int(now()))


func day_of(ts: float) -> String:
	return Time.get_date_string_from_unix_time(int(ts))


## "Sun, 22 Dec 2026 10:15:00 GMT" -> unix seconds (0 if unreadable).
static func parse_http_date(s: String) -> int:
	var parts := s.replace(",", "").split(" ", false)
	if parts.size() < 5:
		return 0
	var months := ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"]
	var mon := months.find(parts[2].to_lower().substr(0, 3)) + 1
	if mon <= 0:
		return 0
	var hms := parts[4].split(":")
	if hms.size() < 3:
		return 0
	var d := {"year": int(parts[3]), "month": mon, "day": int(parts[1]),
		"hour": int(hms[0]), "minute": int(hms[1]), "second": int(hms[2])}
	return Time.get_unix_time_from_datetime_dict(d)
