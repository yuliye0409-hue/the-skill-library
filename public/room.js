import {skills,projects} from '../data.js';
import {showBookDemo} from './book-demo.js';
import {siteConfig} from './site.config.js';
const $ = selector => document.querySelector(selector);
const colors=['#ecebe6','#f26b1d','#efe6d4','#1f4a3a','#edcf68','#235c66','#1d4fd6'];
const libraryTools=projects.filter(project=>project.id!=='ai-question-notebook');
const books=[...skills,...libraryTools].map((item,i)=>({
  item,id:item.id,title:item.name||item.title,group:item.source?'Skills':item.type,
  color:colors[i],image:'./public/covers/'+item.id+'.svg',tilt:[-12,9,-8,13,-11,-9,8][i],
  x:innerWidth/2,y:innerHeight/2,vx:0,vy:0,scale:.15,rotation:0,
}));
const stage=$('#stage'),reader=$('#reader'),search=$('#find');
let filtered=books,group='',grid=false,phase=0,spin=0,drag=null,current=null,point=null,previous=0;
const reduced=matchMedia('(prefers-reduced-motion: reduce)');
const element=(tag,cls,text)=>{const node=document.createElement(tag);node.className=cls||'';node.textContent=text||'';return node;};
function styleCover(node,book){node.style.setProperty('--color',book.color);node.style.setProperty('--image','url("'+new URL(book.image,document.baseURI).href+'")');}
function rows(container,list,empty){
  container.replaceChildren();
  for(const book of list){
    const button=element('button','result'),image=element('img');
    image.src=book.image;image.alt='';button.append(image,book.title);
    button.onclick=()=>openBook(book);container.append(button);
  }
  if(!list.length)container.textContent=empty;
}
function closeMenus(){$('#results').hidden=true;}
let stopBookDemo=()=>{};
reader.addEventListener('close',()=>{if(!reader.open)stopBookDemo();});
function openBook(book){
  closeMenus();current=book;
  $('#kind').textContent=book.group+' / '+book.item.tags.join(' · ');
  $('#title').textContent=book.title;$('#desc').textContent=book.item.description;
  stopBookDemo();
  stopBookDemo=showBookDemo($('#reading-art'),book.id);
  document.querySelector('.sample')?.remove();
  if(book.item.steps){
    let page=0;
    const sample=element('div','sample'),number=element('small'),copy=element('p'),turn=element('button','','翻到下一步 →');
    function renderPage(){
      number.textContent='使用步骤 '+(page+1)+' / '+book.item.steps.length;
      copy.textContent=book.item.steps[page];
      if(!reduced.matches)copy.animate([{opacity:.2,transform:'translateX(5px)'},{opacity:1,transform:'none'}],{duration:260});
    }
    turn.onclick=()=>{page=(page+1)%book.item.steps.length;renderPage();};
    sample.append(number,copy,turn);$('#desc').after(sample);renderPage();
  }
  const links=$('#links');links.replaceChildren();
  const addresses=siteConfig.projects[book.id]||{};
  const actions=book.item.source?[['使用方法与提示词','./?skill='+book.id+'#skills'],['下载 Skill',book.item.download],['技能原文',book.item.source]]:[['在线体验',addresses.demo],['下载扩展 ZIP',addresses.download],['GitHub',addresses.repository]];
  for(const [label,url] of actions){if(!url)continue;const a=element('a','',label);a.href=url;if(label==='下载 Skill')a.download=book.id+'.zip';links.append(a);}
  if(!reader.open)reader.showModal();
}
function shift(dir){const list=filtered.includes(current)?filtered:books;openBook(list[(list.indexOf(current)+dir+list.length)%list.length]);}
$('#prev').onclick=()=>shift(-1);$('#next').onclick=()=>shift(1);$('.close').onclick=()=>reader.close();
reader.onclick=e=>{if(e.target===reader)reader.close();};
for(const book of books){
  const button=element('button','volume');book.el=button;styleCover(button,book);
  button.setAttribute('aria-label','翻阅'+book.title);
  button.append(element('span','back'),element('span','leaves'),element('span','jacket'));
  button.onclick=e=>{if(!book.thrown||e.detail===0)openBook(book);book.thrown=false;};
  $('#volumes').append(button);
}
function filter(){
  const normalize=s=>s.normalize('NFKD').replace(/\p{M}/gu,'').toLowerCase();
  const q=normalize(search.value.trim());
  filtered=books.filter(b=>(!group||group===b.group)&&normalize([b.title,b.group,b.id,b.item.subtitle,...b.item.tags].join(' ')).includes(q));
  for(const b of books){b.el.inert=!filtered.includes(b);b.el.style.opacity=b.el.inert?'0':'1';}
  rows($('#results'),filtered,'没有匹配条目');$('#results').hidden=!q;
}
for(const label of new Set(books.map(b=>b.group))){
  const chip=element('button','',label+' '+books.filter(b=>b.group===label).length);
  chip.setAttribute('aria-pressed','false');chip.onclick=()=>{group=group===label?'':label;for(const btn of $('#chips').children)btn.setAttribute('aria-pressed',btn===chip&&Boolean(group));filter();};
  $('#chips').append(chip);
}
function layout(on){grid=on;document.body.classList.toggle('grid',on);$('#browse').textContent=on?'回到环绕　↶':'浏览馆藏　↗';$('#orbit').setAttribute('aria-pressed',!on);$('#grid').setAttribute('aria-pressed',on);closeMenus();}
$('#browse').onclick=()=>layout(!grid);$('#orbit').onclick=()=>layout(false);$('#grid').onclick=()=>layout(true);
search.oninput=filter;search.onfocus=filter;
document.addEventListener('pointerdown',e=>{if(!e.target.closest('.finder'))closeMenus();});
document.onkeydown=e=>{
  if(reader.open){if(e.key==='ArrowRight')shift(1);if(e.key==='ArrowLeft')shift(-1);return;}
  if(e.key==='Escape'){closeMenus();search.blur();}
  if(e.key==='/'&&document.activeElement!==search){e.preventDefault();search.focus();}
  if(e.target.closest('.finder')){
    const rows=[...$('#results').children],i=rows.indexOf(document.activeElement);
    if(rows.length&&['ArrowDown','ArrowUp'].includes(e.key)){e.preventDefault();rows[(i+(e.key==='ArrowDown'?1:-1)+rows.length)%rows.length].focus();}
    if(e.key==='Enter'&&e.target===search&&filtered.length)openBook(filtered[0]);
  }
};
let mini=0;$('#shuffle').onclick=()=>{phase+=.19;mini=(mini+1)%books.length;$('#shuffle').style.backgroundImage='url('+books[mini].image+')';};
$('#count').textContent=skills.length+' Skills　/　'+libraryTools.length+' 个工具';
stage.onwheel=e=>{if(!grid&&!reader.open&&!e.target.closest('.finder')){e.preventDefault();spin+=Math.max(-100,Math.min(100,e.deltaY))*.00012;}};
stage.onpointerdown=e=>{
  const book=books.find(b=>b.el.contains(e.target));
  if(!book&&e.target.closest('.intro'))return;
  if(book)book.thrown=false;
  drag={book,id:e.pointerId,sx:e.clientX,sy:e.clientY,x:e.clientX,y:e.clientY,vx:0,vy:0,time:e.timeStamp};
  (book?.el||stage).setPointerCapture(e.pointerId);
};
stage.onpointermove=e=>{
  point={x:e.clientX,y:e.clientY};
  if(!drag||drag.id!==e.pointerId)return;
  const dt=Math.max(8,e.timeStamp-drag.time);
  drag.vx=(e.clientX-drag.x)/dt*1000;drag.vy=(e.clientY-drag.y)/dt*1000;
  if(!drag.book)phase+=(e.clientX-drag.x)/stage.clientWidth*.5;
  else if(Math.hypot(e.clientX-drag.sx,e.clientY-drag.sy)>6)drag.book.thrown=true;
  drag.x=e.clientX;drag.y=e.clientY;drag.time=e.timeStamp;
};
function release(){if(drag?.book&&drag.book.thrown){drag.book.vx=drag.vx;drag.book.vy=drag.vy;}drag=null;}
stage.onpointerup=release;stage.onpointercancel=release;stage.onpointerleave=()=>{point=null;};
let w,h,bw,ring,total;
function measure(){
  w=stage.clientWidth;h=stage.clientHeight;const mobile=w<700;
  bw=mobile?Math.min(100,w*.22,h*.125):Math.min(w*.133,h*.205,202);
  stage.style.setProperty('--w',bw+'px');ring=[];total=0;
  const rx=mobile?w*.40:w*.414,ry=Math.max(40,(h-200-bw*1.327)/2);
  for(let i=0;i<=720;i++){
    const t=i*Math.PI/360,c=Math.cos(t),s=Math.sin(t);
    const x=w/2+Math.sign(c)*Math.sqrt(Math.abs(c))*rx,y=h*.51+Math.sign(s)*Math.sqrt(Math.abs(s))*ry;
    if(i)total+=Math.hypot(x-ring[i-1].x,y-ring[i-1].y);
    ring.push({x,y,d:total});
  }
}
new ResizeObserver(measure).observe(stage);measure();
function position(fraction){
  const d=(((fraction%1)+1)%1)*total;let lo=0,hi=720;
  while(lo+1<hi){const mid=(lo+hi)>>1;if(ring[mid].d<d)lo=mid;else hi=mid;}
  const a=ring[lo],b=ring[hi],u=(d-a.d)/(b.d-a.d);return {x:a.x+(b.x-a.x)*u,y:a.y+(b.y-a.y)*u};
}
function frame(time){
  const dt=Math.min(.033,(time-previous)/1000);previous=time;
  if(!document.hidden&&!reader.open){
    const mobile=w<700;
    if(!reduced.matches&&!drag&&!grid){phase+=dt*(.004+spin);spin*=Math.exp(-4*dt);}
    for(const [index,b] of books.entries()){
      const i=filtered.indexOf(b),n=filtered.length;
      const orbit=position(phase+i/Math.max(1,n)),cols=Math.min(mobile?3:6,n)||1;
      let x=grid?w/2+(i%cols-(cols-1)/2)*Math.min(w/(cols+.35),bw*1.45):orbit.x;
      let y=grid?h*.63+(Math.floor(i/cols)-(Math.ceil(n/cols)-1)/2)*bw*1.8:orbit.y;
      if(i<0)y=h+2*bw;
      const held=drag?.book===b&&b.thrown;
      const hover=!mobile&&b.el.matches(':hover');
      let size=grid?.91:hover?1.065:1;
      if(!grid&&!mobile){
        const center=Math.max(0,1-Math.abs(x-w/2)/(w*.24));
        size*=1-center*.39;
        y+=Math.sign(y-h*.51)*center*Math.min(68,h*.09);
      }
      if(held){x=drag.x;y=drag.y;size=1.1;}
      const angle=grid?0:b.tilt*(hover?.45:1);
      if(reduced.matches||held){b.x=x;b.y=y;b.vx=b.vy=0;b.scale=size;b.rotation=angle;}
      else for(let k=0;k<4;k++){
        const t=dt/4;b.vx+=((x-b.x)*120-b.vx*17)*t;b.vy+=((y-b.y)*120-b.vy*17)*t;b.x+=b.vx*t;b.y+=b.vy*t;
        b.scale+=(size-b.scale)*8*t;b.rotation+=(angle-b.rotation)*9*t;
      }
      const ry=reduced.matches||!point?-8:(point.x/w-.5)*19-7;
      b.el.style.transform='translate3d('+(b.x-bw/2)+'px,'+(b.y-bw*.6635)+'px,0) rotateZ('+b.rotation+'deg) rotateY('+ry+'deg) rotateX(5deg) scale('+b.scale+')';
      b.el.style.zIndex=held?'4':'1';
    }
  }
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);
