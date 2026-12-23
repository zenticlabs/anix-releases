// Moving parts of the public page (site.py). Without it every picture is still there, only still.
const calm=matchMedia('(prefers-reduced-motion:reduce)').matches
// The two friends meet once, and the number counts up.
new IntersectionObserver((e,o)=>{if(!e[0].isIntersecting)return;o.disconnect();document.getElementById('meet').classList.add('met')
if(calm)return
const p=document.getElementById('pc'),t0=performance.now()+600,go=t=>{const k=Math.min(1,Math.max(0,(t-t0)/900));p.textContent=Math.round(93*(1-(1-k)**3));if(k<1)requestAnimationFrame(go)};requestAnimationFrame(go)},{threshold:.6}).observe(document.getElementById('meet'))
// The card plays by itself, only while on screen: two taps on the plus, two on Undo, back to the start.
{const $=i=>document.getElementById(i),L=2*Math.PI*32,f=document.querySelector('.plus .f'),steps=[1,1,-1,-1];let n=3,k=0,t
f.style.strokeDasharray=L
const draw=()=>{f.style.strokeDashoffset=L*(1-n/10);$('n').textContent=n;$('undo').classList.toggle('off',n==3)}
const tap=el=>{const d=document.createElement('i');d.className='tap';el.append(d);d.onanimationend=()=>d.remove()}
const step=()=>{const by=steps[k++%4],el=$(by>0?'plus':'undo');tap(el);t=setTimeout(()=>{n+=by;draw();$('n').className='';void $('n').offsetWidth;$('n').className=by>0?'pop':'pop down'
if(by>0){el.classList.add('done');setTimeout(()=>el.classList.remove('done'),750)}
t=setTimeout(step,k%4?1500:2200)},260)}
draw()
if(!calm)new IntersectionObserver(es=>{clearTimeout(t);if(es[0].isIntersecting)t=setTimeout(step,900)},{threshold:.4}).observe($('card'))}
// Compare plays first, then the picture to share, one at a time.
{const [a,b]=document.querySelectorAll('video[data-turn]');let cur=a,t,on=false
const go=v=>{cur=v;v.currentTime=0;if(on)v.play().catch(()=>{})}
a.onended=()=>t=setTimeout(go,500,b);b.onended=()=>t=setTimeout(go,1500,a)
if(!calm)new IntersectionObserver(e=>{on=e[0].isIntersecting;clearTimeout(t)
if(!on)return cur.pause();t=setTimeout(()=>cur.ended?go(cur==a?b:a):cur.play().catch(()=>{}),cur==a&&!a.currentTime?1500:0)},{threshold:.35}).observe(a)}
// The other recordings play only while on screen, and never with reduced motion.
if(calm)document.querySelectorAll('video').forEach(v=>v.controls=true)
else{const o=new IntersectionObserver(es=>es.forEach(e=>e.isIntersecting?e.target.play().catch(()=>{}):e.target.pause()),{threshold:.25})
document.querySelectorAll('video:not([data-turn])').forEach(v=>o.observe(v))}
