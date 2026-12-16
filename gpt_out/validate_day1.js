const fs=require('fs'),vm=require('vm');
const root=__dirname, data=JSON.parse(fs.readFileSync(root+'/world1_levels.json','utf8'));
const types={flock:['count','hp','sway'],gunner:['count','hp','gun'],crow:['n','hp'],kite:['hp'],wall:['hp'],slippers:['n'],cow:['hp'],chest:['hp','guard'],coins:['pattern'],bomber:['hp'],wrench:[]};
const unlock={flock:1,coins:1,wrench:1,gunner:2,cow:2,crow:3,wall:4,chest:4,kite:5,slippers:7,bomber:8};
const limits={flock:{count:[3,14],hp:[.8,2]},gunner:{count:[3,10],hp:[.8,2],gun:[1.2,2.5]},crow:{n:[1,4],hp:[.8,2]},kite:{hp:[.8,2]},wall:{hp:[.8,2]},slippers:{n:[2,6]},cow:{hp:[.8,1.5]},chest:{hp:[1,2],guard:[3,10]},bomber:{hp:[.8,2]}};
function check(test,message){if(!test)throw Error(message)}
check(data.world===1&&data.levels.length===24,'world/level count');
const seen=new Set(),lines=['# World 1 · level summary','','At 200 px/s. Difficulty is an editorial estimate (1–10); boss weight is included.','','| Level | Approx. seconds | New type | Difficulty |','|---:|---:|---|---:|'];
const weights={flock:2,coins:.2,wrench:-1,gunner:3,cow:1,crow:3,wall:2,chest:2,kite:2,slippers:2.5,bomber:3};
for(const l of data.levels){check(Object.keys(l).join()===['level','intent','new','special','boss','events'].join(),`keys ${l.level}`);check(['','chase','delivery','defend','race','pitstop'].includes(l.special),'special');check(['','king','mama'].includes(l.boss),'boss');check(l.events.filter(e=>e.type==='coins').length>=2&&l.events.filter(e=>e.type==='coins').length<=4,'coins');check(l.events.filter(e=>e.type==='wrench').length<=1,'wrench');if(l.level<=2)check(!l.events.some(e=>e.type==='wrench'),'early wrench');if(l.boss)check(l.events.length>=6&&l.events.length<=9,'boss density');
 for(const [i,e] of l.events.entries()){check(e.at>=0&&Number.isInteger(e.at),'at');check(types[e.type]!==undefined,`type ${e.type}`);check(Object.keys(e).join()===['at','type',...types[e.type]].join(),`event keys ${e.type}`);check(l.level>=unlock[e.type],`unlock ${e.type}`);if(i)check(e.at-l.events[i-1].at>=700,'spacing');for(const [field,[min,max]] of Object.entries(limits[e.type]||{}))check(e[field]>=min&&e[field]<=max,`range ${e.type}.${field}`);seen.add(e.type)}
 check(!l.new||l.events.some(e=>e.type===l.new),'new missing');
 const score=l.events.reduce((n,e)=>n+weights[e.type],0)+(l.boss==='king'?19:l.boss==='mama'?25:0);
 const difficulty=Math.min(10,Math.max(1,Math.round(score/4.5)));
 lines.push(`| ${l.level} | ${Math.round(l.events.at(-1).at/200)} | ${l.new||'—'} | ${difficulty} |`);
}
check(seen.size===11,'event coverage');check(data.levels.filter(l=>l.boss).map(l=>l.level).join()==='6,12,18,24','boss levels');
fs.writeFileSync(root+'/world1_summary.md',lines.join('\n')+'\n');
const html=fs.readFileSync(root+'/level_viewer.html','utf8'),js=html.match(/<script>([\s\S]*?)<\/script>/)[1];new vm.Script(js);
console.log('Validated 24 levels, event schema/ranges, timing, unlocks, boss slots and viewer JavaScript.');
