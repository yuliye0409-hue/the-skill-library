// These local storyboards illustrate each tool with sample inputs and outputs.
const keyboard = '<div class="demo-keyboard" aria-label="键盘与鼠标"><i></i><b></b></div>';
const landscape = '<div class="demo-landscape" aria-label="夕阳与山脊"></div>';
const mark = '<div class="demo-mark">◐</div>';
const demos = {
  'nano-banana-product-swap': {
    title:'把产品放进参考光线', color:'#846319', stages:['产品','参考','提示词'],
    frames:[
      ['产品图 · 外观提取','<strong>磨砂白杯</strong><small>圆柱杯身 / 弧形杯柄</small>','记录可见的轮廓和表面材质。'],
      ['参考图 · 环境拆解','<strong>浅木桌 × 窗光</strong><small>左侧柔光 / 右侧留白</small>','提取布景与机位，用白杯替换参考图里的主体。'],
      ['双语输出 · 节选','<strong>磨砂白杯置于浅木桌上</strong><small>A matte white mug on pale wood, softly lit from the left.</small>','把两个来源合并成同一画面描述，分别复制中英文版本。']
    ]
  },
  'ecommerce-sku-template-swap': {
    title:'同夹素材到批量套版', color:'#235c66', stages:['预检','首图','批量'],
    frames:[
      ['同夹扫描 · 比例锁定','<strong>原渲染图 3:4 × 替换 SKU</strong><small>白底预处理 / 提取背光与遮挡</small>','自动读取画幅比例与产品视觉特征，不改动背景与前景人手。'],
      ['首图试点 · 局部自检','<strong>Nano 3 首图确认</strong><small>比例偏差 ≤ 2% / 100% 放大验真</small>','先出第一张并核查字符、背光与防变形，确认无误再放行。'],
      ['批量出图 · 同比例交付','<strong>多色 SKU 批量替换</strong><small>场景一致 / 外观一致 / 零畸变</small>','沿用已验证配方批量生成其余款式并输出尺寸验收表。']
    ]
  },
  'office-keyboard-mouse-tvc': {
    title:'把 15 秒分给三个镜头', color:'#bf5833', stages:['开场','操作','收尾'],
    frames:[
      ['00–03 s · 俯拍全景', keyboard, '从空桌面开始，让键盘和鼠标进入画面。'],
      ['03–11 s · 触键特写', '<div class="demo-keycap">Enter ↵</div>', '切到单颗按键，拍下一次完整的按压和回弹。'],
      ['11–15 s · 产品定格','<div class="demo-cutlist"><span>桌面<br>3 s</span><span>触键<br>8 s</span><span>定格<br>4 s</span></div>','将三个镜头拼成 15 秒，结尾回到完整产品。']
    ]
  },
  'copywriting-master': {
    title:'本土化文案到原尺寸自动改图', color:'#b24d28', stages:['策划','排版','批量'],
    frames:[
      ['扫描与三版策划','<strong>批量详情图 × 本土语境</strong><small>痛点 / 行动 / 情感三版文案</small>','自动读取像素尺寸并对超长图补边防变形，精准锁定参数与去标要求。'],
      ['五级排版 · 首图验真','<strong>Montserrat + Inter 紧行距</strong><small>首图 Nano 3 生成 / 双图质检</small>','按五级主副层级与 1.05x 紧行距生成首图，确认字宽与留白后再放行。'],
      ['批量改字 · 1:1 还原','<strong>全系列统一字体与尺寸</strong><small>1440×H 像素精确一致</small>','锁定已确认规范批量出图并裁回补边，零畸变交付整套详情页。']
    ]
  },
  'amazon-keyboard-video-v8': {
    title:'拆解一次触键的分镜',color:'#4c6198',stages:['构图','动作','衔接'],
    frames:[
      ['镜头 02 · 近景',keyboard,'固定机位，将空格键放在画面中央。'],
      ['02A · 按下','<div class="demo-keycap">Space</div>','食指垂直落下，按键到达最低点。'],
      ['02B · 回弹','<strong>Release → Cut</strong><small>指尖离开，再切回桌面全景</small>','在回弹结束时切镜，让动作完整落在同一镜头。']
    ]
  },
  'brand-design-fullcase-workflow': {
    title:'从一个符号到一套识别',color:'#306447',stages:['概念','识别','应用'],
    frames:[
      ['咖啡店 · 品牌概念','<strong>半日咖啡</strong><small>午后光影 / 街角小店</small>','用半明半暗的圆，提取“半日”的视觉线索。'],
      ['标志与主色',mark+'<div class="demo-swatches"><i></i><i></i><i></i></div>','固定符号比例，并确定墨绿、奶油白和暖橙。'],
      ['包装试排','<div class="demo-pack">◐<br>半日咖啡<small>HALF DAY COFFEE</small></div>','将同一个符号和字标排进咖啡豆袋。']
    ]
  },
  'prompt-tool': {
    title:'把参考图写成双语提示词',color:'#285bc1',stages:['选图','描述','复制'],
    frames:[
      ['悬停网页图片',landscape,'选中一张夕阳山景图，打开图片工具。'],
      ['生成描述',landscape+'<small>山脊 · 低角度暖光</small>','点击生成，查看图片中的主体和光线。'],
      ['双语结果','<strong>夕照山脊</strong><small>A mountain ridge in warm sunset light.</small>','分别复制中文或英文提示词，用于下一次创作。']
    ]
  }
};

export function showBookDemo(host,id) {
  const demo=demos[id];
  host.replaceChildren();
  if (!demo) return () => {};
  host.style.setProperty('--demo-ink',demo.color);
  const reduced=matchMedia('(prefers-reduced-motion: reduce)');
  const view=document.createElement('div');
  view.className='demo-leaf';
  view.innerHTML='<small>操作演示 · 样例</small><h3></h3><div class="demo-scene"><small></small><div class="demo-art"></div></div><p class="demo-note"></p><div class="demo-controls" role="group" aria-label="演示播放控制"></div>';
  view.querySelector('h3').textContent=demo.title;
  host.append(view);
  const controls=view.querySelector('.demo-controls');
  let frame=0,timer;
  const toggle=document.createElement('button');
  function playback(on) {
    clearInterval(timer);
    timer=on ? setInterval(()=>{if(!document.hidden) draw((frame+1)%demo.frames.length);},4000) : null;
    toggle.textContent=on?'Ⅱ':'▶';
    toggle.setAttribute('aria-label',on?'暂停演示':'播放演示');
  }
  const buttons=demo.stages.map((label,index)=>{
    const btn=document.createElement('button');
    btn.textContent=label;
    btn.onclick=()=>{playback(false);draw(index);};
    controls.append(btn);
    return btn;
  });
  toggle.onclick=()=>playback(!timer);
  controls.append(toggle);
  function draw(index) {
    frame=index;
    const [label,art,note]=demo.frames[index];
    const scene=view.querySelector('.demo-scene');
    scene.querySelector('small').textContent=label;
    scene.querySelector('.demo-art').innerHTML=art;
    view.querySelector('.demo-note').textContent=note;
    buttons.forEach((btn,i)=>btn.setAttribute('aria-pressed',i===index));
    if (!reduced.matches) scene.animate([{opacity:.35,transform:'translateY(5px)'},{opacity:1,transform:'none'}],{duration:420});
  }
  const motionChange=()=>{if(reduced.matches) playback(false);};
  reduced.addEventListener('change',motionChange);
  draw(0);
  playback(!reduced.matches);
  return ()=>{clearInterval(timer);reduced.removeEventListener('change',motionChange);};
}
