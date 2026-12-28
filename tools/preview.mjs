// Lossless BGRA TGA -> RGBA PNG for browsers. Keep the 256x256 game pixels.
import { readFileSync, writeFileSync } from 'node:fs';
import { crc32, deflateSync } from 'node:zlib';
const root = new URL('../', import.meta.url);
const file = path => new URL(path, root);
const u32 = n => {const b=Buffer.alloc(4); b.writeUInt32BE(n); return b};
function chunk(type,bytes) {
  const block=Buffer.concat([Buffer.from(type),bytes]);
  return Buffer.concat([u32(bytes.length),block,u32(crc32(block))]);
}
function png(tga) {
  const w=tga.readUInt16LE(12), h=tga.readUInt16LE(14);
  if(tga[2]!==2 || tga[16]!==32 || (tga[17]&16)) throw Error('Expected uncompressed left-origin 32 bit TGA');
  const data=Buffer.alloc((1+4*w)*h);
  for(let y=0;y<h;y++) for(let x=0;x<w;x++){
    const p=18+tga[0]+4*((tga[17]&32 ? y : h-y-1)*w+x), q=y*(1+4*w)+1+4*x;
    data[q]=tga[p+2]; data[q+1]=tga[p+1]; data[q+2]=tga[p]; data[q+3]=tga[p+3];
  }
  return Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),
    chunk('IHDR',Buffer.concat([u32(w),u32(h),Buffer.from([8,6,0,0,0])])),
    chunk('IDAT',deflateSync(data,{level:9})),chunk('IEND',Buffer.alloc(0))]);
}
let html=readFileSync(file('preview/index.html'),'utf8');
for (const name of ['Dew','Hare','Ward']) {
  const bytes=png(readFileSync(file('ArachnophobiaShield/Media/'+name+'.tga')));
  writeFileSync(file('preview/'+name+'.png'),bytes);
  html=html.replaceAll('"'+name+'.png"', '"data:image/png;base64,'+bytes.toString('base64')+'"');
}
for (const name of ['Drop','Bloom','Rest']) {
  const bytes=readFileSync(file('ArachnophobiaShield/Media/'+name+'.ogg'));
  html=html.replaceAll('"../ArachnophobiaShield/Media/'+name+'.ogg"', '"data:audio/ogg;base64,'+bytes.toString('base64')+'"');
}
for(const name of ["Setup","News","Feedback","Contrast","Forever"]) {
  const svg=readFileSync(file("preview/"+name+".svg"));
  html=html.replaceAll('"'+name+'.svg"', '"data:image/svg+xml;base64,'+svg.toString('base64')+'"');
}
writeFileSync(file('dist/Vorschau.html'),html);
