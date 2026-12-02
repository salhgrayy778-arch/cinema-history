(() => {
  const rooms = [
    {slug:'motion', title:'توهم حرکت', name:'زئوتروپ', zone:'پیش از پرده', copy:'از شکاف‌های استوانه نگاه کن. وقتی طبل می‌چرخد، چشم طرح‌های جداگانه را به صورت حرکتی پیوسته می‌بیند.', source:'co8084766/zoetrope-drum'},
    {slug:'projection', title:'نور روی پرده', name:'سینماتوگراف لومیر', zone:'ثبت و نمایش', copy:'سینماتوگراف سه کار را در یک دستگاه جمع می‌کرد؛ فیلم‌برداری، چاپ فیلم و نمایش. نمونهٔ ۳۵ میلی‌متری ثبت‌شده در مجموعهٔ موزه را ژول کارپانتیه در ۱۸۹۶ ساخت.', source:'co8084630/lumiere-cinematographe'},
    {slug:'sound', title:'اتاق صدا', name:'میکروفن نواری', zone:'شنیدن تصویر', copy:'این اتاق به ابزار ضبط صدا اختصاص دارد. در مجموعهٔ موزه می‌توان نمونهٔ میکروفن نواری مارکونی–بی‌بی‌سی از نوع AXBT را دید و آن را با بازسازی این اتاق مقایسه کرد.', source:'co35179/marconi-bbc-ribbon-microphone'}
  ];
  const museum=document.getElementById('museum'), scene=document.getElementById('museumScene'), dialog=document.getElementById('exhibit');
  const href=i=>i===rooms.length?'#library':'#room-'+rooms[i].slug;
  const image=i=>'./assets/room-'+i+'.webp';
  function render(focus=false){
    const hash=location.hash;
    const index=rooms.findIndex(r=>hash=== '#room-'+r.slug);
    const library=hash==='#library';
    const active=(!hash || hash==='#museum' || index>=0 || library) && !new URLSearchParams(location.search).has('code');
    document.documentElement.classList.toggle('museum-open',active);
    museum.hidden=!active;
    if(dialog.open)dialog.close();
    if(!active)return;
    const room=rooms[index];
    if(room){
      scene.innerHTML=`<article class="room-view" data-room="${room.slug}"><div class="room-photo"><img src="${image(index)}" alt="بازسازی اتاق ${room.title}"><button type="button" class="object-pin" data-exhibit="${index}">＋　${room.name}</button></div><div class="room-copy"><small>${room.zone}</small><h1>${room.title}</h1><p>${room.copy}</p><button class="object-link" data-exhibit="${index}">مشاهدهٔ شیء و سند موزه ↗</button><div class="room-actions"><a class="museum-primary" href="${href(index+1)}">${index===2?'از درِ کتابخانه وارد شو':'ورود به اتاق بعدی'} ←</a><a href="${index?href(index-1):'#museum'}">بازگشت</a></div></div></article>`;
    }else if(library){
      scene.innerHTML='<article class="library-view"><div class="book-cover"><small lang="en">FILM HISTORY</small><strong>تاریخ<br>سینما</strong><span>بوردول و تامپسون</span></div><div><small>پایان بازدید · کتابخانه</small><h1>تاریخ سینما</h1><p>دیوید بوردول و کریستین تامپسون<br>ترجمهٔ روبرت صافاریان</p><a class="museum-primary" href="#chapters">باز کردن فصل‌های کتاب ←</a><a class="library-back" href="#room-sound">بازگشت به اتاق صدا</a></div></article>';
    }else{
      scene.innerHTML=`<div class="museum-title"><div><small lang="en">CINEMA HISTORY MUSEUM</small><h1>از حرکت تا صدا<span>.</span></h1></div><p>سه اتاق، سه شیء سینمایی.<br>درِ آخر به کتاب تاریخ سینما باز می‌شود.</p></div><div class="gallery-doors">${rooms.map((r,i)=>`<a class="gallery-door" href="${href(i)}"><img src="${image(i)}" alt=""><div><small>${r.zone}</small><h2>${r.title}</h2><span>ورود به اتاق　←</span></div></a>`).join('')}</div>`;
    }
    bindRoomMotion();
    if(focus){window.scrollTo(0,0);const h=scene.querySelector('h1');h.tabIndex=-1;h.focus({preventScroll:true});}
  }
  let motionFrame=0;
  function bindRoomMotion(){
    const targets=scene.querySelectorAll('.gallery-door,.room-photo,.book-cover');
    scene.onpointermove=event=>{
      if(!event.isPrimary)return;
      const bounds=scene.getBoundingClientRect();
      const x=(event.clientX-bounds.left)/bounds.width-.5;
      const y=(event.clientY-bounds.top)/bounds.height-.5;
      cancelAnimationFrame(motionFrame);
      motionFrame=requestAnimationFrame(()=>{
        targets.forEach((element,index)=>{
          const factor=element.classList.contains('book-cover')?11:8;
          element.style.setProperty('--shift-x',(x*factor*(index%2?1:-1)).toFixed(2)+'px');
          element.style.setProperty('--shift-y',(y*factor).toFixed(2)+'px');
          element.style.setProperty('--tilt-x',(y*-3).toFixed(2)+'deg');
          element.style.setProperty('--tilt-y',(x*4*(index%2?1:-1)).toFixed(2)+'deg');
        });
      });
    };
    scene.onpointerleave=()=>{
      targets.forEach(element=>{
        element.style.setProperty('--shift-x','0px');element.style.setProperty('--shift-y','0px');
        element.style.setProperty('--tilt-x','0deg');element.style.setProperty('--tilt-y','0deg');
      });
    };
  }
  let walking=false;
  scene.addEventListener('click',async event=>{
    const door=event.target.closest('.gallery-door,.room-actions .museum-primary');
    if(!door || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey || matchMedia('(prefers-reduced-motion: reduce)').matches)return;
    event.preventDefault();
    if(walking)return;
    walking=true;
    const origin=location.href;
    const surface=door.querySelector('img') || scene.querySelector('.room-photo img');
    try{
      await surface.animate([{transform:'scale(1)',opacity:1},{transform:'scale(1.34)',opacity:.28}],{duration:380,easing:'ease-in',fill:'forwards'}).finished;
    }finally{
      walking=false;
      if(location.href===origin)location.hash=door.hash;
    }
  });
  scene.addEventListener('click',e=>{
    const button=e.target.closest('[data-exhibit]');if(!button)return;
    const i=Number(button.dataset.exhibit),r=rooms[i];
    document.getElementById('exhibitBody').innerHTML=`<div class="object-closeup"><img src="${image(i)}" alt="تصویر بازسازی‌شدهٔ ${r.name}"></div><small>تصویر بازسازی‌شدهٔ نمایشگاه</small><h2>${r.name}</h2><p>${r.copy}</p><a href="https://collection.sciencemuseumgroup.org.uk/objects/${r.source}" target="_blank" rel="noopener">مشاهدهٔ شیء مستند در Science Museum Group ↗</a>`;
    dialog.showModal();
  });
  window.addEventListener('hashchange',()=>render(true));
  render();
})();
