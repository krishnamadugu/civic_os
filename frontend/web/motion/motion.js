(() => {
  const layers = [...document.querySelectorAll('.layer')];
  const stage = document.getElementById('stage');
  const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const clamp = (x,a=0,b=1) => Math.max(a,Math.min(b,x));
  const ease = x => 1-Math.pow(1-clamp(x),3);
  const lerp = (a,b,t) => a+(b-a)*t;
  const range = (x,a,b) => clamp((x-a)/(b-a));
  const set = (el, props) => { if(el) Object.assign(el.style,props); };
  let pointerX=0,pointerY=0,ticking=false;
  const openedAt=performance.now();
  stage.addEventListener('pointermove',e=>{pointerX=(e.clientX/innerWidth-.5)*2;pointerY=(e.clientY/innerHeight-.5)*2;request();});
  const trust=[['The fields agree','See which record supplied each fact.'],['The setback is clear','Compare the proposed front edge with the fictional limit.'],['The source is traceable','Read the archive version behind the result.'],['The next step is visible','Carry unresolved questions into a human review.']];
  function render(){
    ticking=false;
    const max=document.documentElement.scrollHeight-innerHeight;
    // Section handoffs follow the measured reference scroll stops at 1440×900.
    const anchors=[0,1200,3500,4500,8200,10100,12900,17600,18500,20400,21300,22300,23229,24165,25063];
    const y=clamp(scrollY/Math.max(1,max))*25225;
    let segment=anchors.findIndex((v,i)=>i<anchors.length-1&&y>=v&&y<anchors[i+1]);
    if(segment<0)segment=13;
    const p=y>=25063?14:segment+(y-anchors[segment])/(anchors[segment+1]-anchors[segment]);
    const base=Math.min(14,Math.floor(p));
    const incoming=ease(range(p,base+.64,base+1));
    layers.forEach((layer,i)=>{
      const current=i===base;
      const next=i===base+1&&base<14;
      layer.classList.toggle('active',current||next);
      set(layer,{opacity:current||next?1:0,
        transform:next?`translate3d(0,${(1-incoming)*100}%,0)`:'translate3d(0,0,0)',
        zIndex:i+1});
      const exit=current?1-range(p,i+.46,i+.7):1;
      layer.querySelectorAll(':scope > h1,:scope > h2,:scope > p').forEach(el=>{
        if(!el.classList.contains('explain')&&!el.classList.contains('side-copy'))el.style.opacity=exit;
      });
    });
    const navScene=(incoming>.72&&base<14)?base+1:base;
    document.querySelector('.nav').classList.toggle('light',[4,5,6,8,9,10,11].includes(navScene));
    const hero=layers[0],h=clamp(p);
    const intro=reduce?1:ease(clamp((performance.now()-openedAt-1450)/850));
    set(hero.querySelector('h1'),{transform:`translate3d(-50%,${(1-intro)*70-h*90}px,0)`,opacity:intro*(1-range(h,.3,.65))});
    set(hero.querySelector('.sub'),{opacity:1-range(h,.25,.68)});
    set(hero.querySelector('.hero-record'),{transform:`translate3d(-50%,${-h*38}%,0) scale(${lerp(.75,1.3,h)})`,opacity:lerp(.18,.8,h)});
    const drift=reduce?0:Math.sin(performance.now()/2600)*7;
    set(hero.querySelector('.glass-a'),{transform:`translate3d(${pointerX*12}px,${-h*230+drift+pointerY*8}px,0) scale(${lerp(.7,1.22,h)})`});
    set(hero.querySelector('.glass-b'),{transform:`translate3d(${-pointerX*12}px,${-h*260-drift-pointerY*8}px,0) scale(${lerp(.7,1.2,h)})`});
    const r=layers[1].querySelector('.records-large'),q=range(p,.4,1.4);
    set(r,{transform:`translate3d(-50%,${(1-q)*48}%,0) scale(${lerp(.72,1.12,q)}) rotate(${lerp(-8,0,q)}deg)`});
    set(layers[1].querySelector('.transition-plan'),{transform:`translate3d(0,${-q*75}%,0) rotate(${lerp(45,0,q)}deg)`,opacity:1-range(q,.5,.9)});
    layers[2].querySelectorAll('.fragments i').forEach((el,i)=>{const t=range(p,1.55,2.55);set(el,{transform:`translate3d(${(i%2?1:-1)*t*80}px,${(i%3-1)*t*90}px,0) scale(${lerp(.4,1.3,t)})`,opacity:t});});
    set(layers[2].querySelector('.proof'),{opacity:range(p,1.8,2.35)});
    const v=range(p,2.55,3.4);set(layers[3].querySelector('.full-object'),{transform:`translate3d(${-v*24}%,${v*12}%,0) rotate(${lerp(-18,-4,v)}deg) scale(${lerp(.8,1.2,v)})`});
    const focus=range(p,3.8,4.65);set(layers[4].querySelector('.statement'),{transform:`translate3d(${-focus*23}vw,0,0) scale(${lerp(1,.7,focus)})`});set(layers[4].querySelector('.explain'),{opacity:focus});set(layers[4].querySelector('.blurred-record'),{filter:`blur(${lerp(15,0,focus)}px)`});
    const pages=range(p,4.7,5.5);set(layers[5].querySelector('.page-row'),{transform:`translate3d(${lerp(-55,0,pages)}%,0,0)`});
    const t=range(p,5.75,6.7),idx=Math.min(3,Math.floor(t*4));document.getElementById('trust-number').textContent=`0${idx+1} / 04`;document.getElementById('trust-title').textContent=trust[idx][0];document.getElementById('trust-body').textContent=trust[idx][1];set(layers[6].querySelector('.plan-orbit img'),{transform:`rotate(${t*120}deg) scale(${lerp(.8,1.12,t)})`});
    const j=range(p,6.75,7.65);layers[7].querySelectorAll('.journey li').forEach((el,i)=>set(el,{opacity:range(j,i*.21,(i+1)*.21+.1),transform:`translate3d(${(1-range(j,i*.21,(i+1)*.21+.1))*40}px,0,0)`}));set(layers[7].querySelector('.plot-small'),{transform:`translate3d(0,${-j*12}%,0) scale(${lerp(.75,1.05,j)})`});
    const list=range(p,7.8,8.55);layers[8].querySelectorAll('.listing div').forEach((el,i)=>set(el,{opacity:range(list,i*.25,(i+1)*.25+.1),transform:`translate3d(0,${(1-range(list,i*.25,(i+1)*.25+.1))*35}px,0)`}));
    const people=range(p,8.75,9.3);layers[9].querySelectorAll('.roles div').forEach((el,i)=>set(el,{opacity:range(people,i*.15,.45+i*.15),transform:`translate3d(0,${(1-range(people,i*.15,.45+i*.15))*30}px,0)`}));const insight=range(p,9.8,10.55);layers[10].querySelectorAll('.insight-columns article').forEach((el,i)=>set(el,{opacity:range(insight,i*.22,.42+i*.22),transform:`translate3d(0,${(1-range(insight,i*.22,.42+i*.22))*35}px,0)`}));
    const invite=range(p,10.8,11.65);set(layers[12].querySelector('.plan-right'),{transform:`translate3d(0,${(1-invite)*40}%,0) scale(${lerp(.75,1.1,invite)})`});
    const close=range(p,11.4,12);set(layers[12].querySelector('.closing-folder'),{transform:`translate3d(-50%,${-close*48}%,0) scale(${lerp(.65,1,close)})`,opacity:close});
    const photo=range(p,12.6,13.7);set(layers[13].querySelector('.photo-plot'),{transform:`scale(${lerp(1.3,1.04,photo)}) translate3d(0,${-photo*4}%,0)`});
    const photoStory=range(p,12.72,13.12)*(1-range(p,13.53,13.78));set(layers[13].querySelector('.photo-story'),{opacity:photoStory,transform:`translate3d(0,${(1-photoStory)*28}px,0)`,pointerEvents:photoStory>.9?'auto':'none'});
    const foot=range(p,13.7,14);set(layers[14].querySelector('.footer-links'),{opacity:foot,transform:`translate3d(0,${(1-foot)*30}px,0)`});
    if(p<1&&!reduce)request();
  }
  function request(){if(!ticking){ticking=true;requestAnimationFrame(render)}}
  let wheelTarget=0,wheelFrame=0,firstWheel=true;
  function easeWheel(){
    const d=wheelTarget-scrollY;
    if(Math.abs(d)<.6){scrollTo(0,wheelTarget);wheelFrame=0;return;}
    scrollTo(0,scrollY+d*.24);
    wheelFrame=requestAnimationFrame(easeWheel);
  }
  addEventListener('wheel',e=>{
    if(e.ctrlKey)return;
    e.preventDefault();
    if(!wheelFrame&&Math.abs(wheelTarget-scrollY)>10)wheelTarget=scrollY;
    wheelTarget=clamp(wheelTarget+e.deltaY*(firstWheel?.98:1.2),0,document.documentElement.scrollHeight-innerHeight);
    firstWheel=false;
    if(!wheelFrame)wheelFrame=requestAnimationFrame(easeWheel);
  },{passive:false});
  addEventListener('scroll',request,{passive:true});addEventListener('resize',request);request();
})();
