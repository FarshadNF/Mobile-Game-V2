// Runs with Node when Python is unavailable; reads the same editorial plan.
const fs = require('fs');
const source = fs.readFileSync(__dirname + '/build_world1.py', 'utf8');
const quoted = s => [...s.matchAll(/"([^"\n]*)"/g)].map(m => m[1]);
const block = (start, stop) => source.split(start)[1].split(stop)[0];
const intents = quoted(block('INTENTS = [', ']'));
const plans = quoted(block('PLAN = [', ']'));
const newcomers = {1:'flock',2:'gunner',3:'crow',4:'wall',5:'kite',7:'slippers',8:'bomber',9:'cow',10:'chest'};
const specials = {4:'delivery',10:'chase',16:'pitstop',22:'defend'};
const bosses = {6:'king',12:'mama',18:'king',24:'mama'};
const unlock = {flock:1,coins:1,wrench:1,gunner:2,cow:2,crow:3,wall:4,chest:4,kite:5,slippers:7,bomber:8};
function params(type,n){switch(type){
 case 'flock':return {count:Math.min(14,3+Math.floor(n/3)),hp:1,sway:n>=11};
 case 'coins':return {pattern:n%2?'zigzag':'line'};
 case 'wrench':return {};
 case 'gunner':return {count:Math.min(10,3+Math.floor(n/5)),hp:1,gun:2.2};
 case 'crow':return {n:Math.min(4,1+Math.floor(n/10)),hp:1};
 case 'wall':case 'kite':case 'bomber':case 'cow':return {hp:1};
 case 'slippers':return {n:Math.min(6,2+Math.floor(n/7))};
 case 'chest':return {hp:1,guard:Math.min(10,3+Math.floor(n/5))};
 default:throw Error(type);
}}
if(intents.length!==24||plans.length!==24)throw Error('Editorial plan must have 24 entries');
const levels=plans.map((plan,i)=>{const level=i+1,kinds=plan.split(' '),end=level===1?11000:Math.min(20800,13500+(level-2)*310);
 const events=kinds.map((type,j)=>({at:600+Math.round(j*(end-600)/(kinds.length-1)),type,...params(type,level)}));
 if(kinds.filter(x=>x==='coins').length<2||kinds.filter(x=>x==='coins').length>4)throw Error('coin count '+level);
 if(events.some((e,j)=>level<unlock[e.type]||(j>0&&e.at-events[j-1].at<700)))throw Error('spacing/unlock '+level);
 if(bosses[level]&&events.length>9)throw Error('boss approach '+level);
 return {level,intent:intents[i],new:newcomers[level]||'',special:specials[level]||'',boss:bosses[level]||'',events};
});
fs.writeFileSync(__dirname+'/world1_levels.json',JSON.stringify({world:1,levels},null,2)+'\n');
console.log(`Wrote ${levels.length} levels; ${levels.reduce((n,l)=>n+l.events.length,0)} cues`);
