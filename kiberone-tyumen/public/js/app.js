/* KIBERone Tyumen prototype — минимальный JS, подключается с defer */
(function(){
  'use strict';
  var f=document.getElementById('req-form'); if(!f) return;
  var phone=f.querySelector('#phone');
  phone.addEventListener('input',function(){
    var d=phone.value.replace(/\D/g,'');
    if(d[0]==='8') d='7'+d.slice(1);
    if(d[0]!=='7') d='7'+d;
    d=d.slice(0,11);
    var out='+7';
    if(d.length>1) out+=' ('+d.slice(1,4);
    if(d.length>=4) out+=') '+d.slice(4,7);
    if(d.length>=7) out+='-'+d.slice(7,9);
    if(d.length>=9) out+='-'+d.slice(9,11);
    phone.value=out;
  });
  var msg=document.getElementById('form-msg');
  f.addEventListener('submit',function(e){
    e.preventDefault();
    msg.className='msg'; msg.textContent='';
    var name=f.name.value.trim(), digits=phone.value.replace(/\D/g,'');
    if(name.length<2){return fail('Укажите имя (минимум 2 символа).');}
    if(digits.length!==11){return fail('Телефон в формате +7 (XXX) XXX-XX-XX.');}
    if(!f.consent.checked){return fail('Нужно согласие на обработку персональных данных.');}
    var btn=f.querySelector('button'); btn.disabled=true; btn.textContent='Отправляем…';
    fetch(f.action,{method:'POST',body:new FormData(f),headers:{'Accept':'application/json'}})
      .then(function(r){return r.json().then(function(j){return {ok:r.ok,j:j};});})
      .then(function(res){
        if(res.ok&&res.j.ok){f.reset();msg.className='msg ok';msg.textContent='Заявка №'+res.j.id+' принята! Менеджер перезвонит в рабочее время (10:00–18:00).';}
        else{fail((res.j&&res.j.error)||'Не удалось отправить заявку. Позвоните +7 (3452) 53-00-69.');}
      })
      .catch(function(){fail('Сервер недоступен. Позвоните +7 (3452) 53-00-69.');})
      .finally(function(){btn.disabled=false;btn.textContent='Записаться на пробное занятие';});
  });
  function fail(t){msg.className='msg err';msg.textContent=t;}
  var y=document.getElementById('year'); if(y) y.textContent=new Date().getFullYear();
})();
