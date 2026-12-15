// Local render of the same source/filter idea when Python + numpy are unavailable.
const fs=require('fs'),path=require('path');
const rate=22050,out=path.join(__dirname,'voices');fs.mkdirSync(out,{recursive:true});
const emotions=['happy','scared','proud','annoyed','surprised','sad'];
const vowels=[[700,1200,2600],[390,1950,2750],[520,1550,2500],[480,950,2400],[330,850,2200]];
const shifts={happy:1.14,scared:1.42,proud:.94,annoyed:.88,surprised:1.27,sad:.80};
const contours={happy:.22,scared:.55,proud:-.12,annoyed:-.26,surprised:.42,sad:-.40};
function random(seed){let state=seed>>>0;return ()=>((state=(1664525*state+1013904223)>>>0)/4294967296)}
function render(person,emotion,variation){const nut=person==='nut',rng=random(20261215+variation*101+emotions.indexOf(emotion)*13+(nut?997:0));
 const length=nut?.53+rng()*.29:.56+rng()*.48,syllables=nut?3+Math.floor(rng()*2):2+Math.floor(rng()*2),gap=nut?.018:.055,duration=(length-gap*(syllables-1))/syllables;
 const samples=new Float64Array(Math.round(length*rate));let offset=0;
 for(let s=0;s<syllables;s++){const vowel=vowels[Math.floor(rng()*vowels.length)],pitch=(nut?245:115)*shifts[emotion]*(.92+rng()*.16)*(1+s*.025),n=Math.floor(duration*rate);
  const filters=vowel.map((f,j)=>{const w=2*Math.PI*f/rate,a=Math.sin(w)/(2*[4,6,8][j]),d=1+a;return {b:a/d,a1:-2*Math.cos(w)/d,a2:(1-a)/d,x1:0,x2:0,y1:0,y2:0}});
  let phase=0;for(let i=0;i<n;i++){const t=i/rate;phase+=2*Math.PI*pitch*(1+contours[emotion]*(t/duration-.5))/rate;
   let source=(rng()-.5)*.07;for(let h=1;h<=14;h++)source+=Math.sin(h*phase)/h;
   let value=0;filters.forEach((f,j)=>{const y=f.b*source-f.b*f.x2-f.a1*f.y1-f.a2*f.y2;f.x2=f.x1;f.x1=source;f.y2=f.y1;f.y1=y;value+=[1,.7,.32][j]*y});
   const envelope=Math.max(0,Math.min(1,t/.025,(duration-t)/.045));if(offset+i<samples.length)samples[offset+i]=value*envelope;
  }offset+=n+Math.round(gap*rate)
 }
 const fade=Math.floor(rate*.018);for(let i=0;i<fade;i++){samples[i]*=i/fade;samples[samples.length-i-1]*=i/fade}
 let peak=0;for(const x of samples)peak=Math.max(peak,Math.abs(x));const buffer=Buffer.alloc(44+samples.length*2);
 buffer.write('RIFF',0);buffer.writeUInt32LE(buffer.length-8,4);buffer.write('WAVEfmt ',8);buffer.writeUInt32LE(16,16);buffer.writeUInt16LE(1,20);buffer.writeUInt16LE(1,22);buffer.writeUInt32LE(rate,24);buffer.writeUInt32LE(rate*2,28);buffer.writeUInt16LE(2,32);buffer.writeUInt16LE(16,34);buffer.write('data',36);buffer.writeUInt32LE(samples.length*2,40);
 for(let i=0;i<samples.length;i++)buffer.writeInt16LE(Math.round(Math.max(-1,Math.min(1,samples[i]*.84/(peak||1)))*32767),44+i*2);
 fs.writeFileSync(path.join(out,`${person}_${emotion}_${variation}.wav`),buffer);
}
for(const p of ['bolt','nut'])for(const e of emotions)for(let v=1;v<=3;v++)render(p,e,v);
console.log('Rendered 36 mono 16-bit 22050 Hz WAVs.');
