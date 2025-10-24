// Front-end app.js: handles tasks CRUD via fetch, countdown and ICS export
(function(){
  const taskList = document.getElementById('taskList');
  const addForm = document.getElementById('addTaskForm');
  const summary = document.getElementById('summary');
  const countdownEl = document.getElementById('countdown');
  const downloadBtn = document.getElementById('downloadIcs');

  async function fetchTasks(){
    const res = await fetch('/api/tasks/');
    if(!res.ok) return [];
    const data = await res.json();
    return data.tasks || [];
  }

  function renderTasks(tasks){
    taskList.innerHTML = '';
    tasks.forEach(t => {
      const li = document.createElement('li');
      li.className = 'task' + (t.done? ' done':'');
      li.setAttribute('data-id', t.id);
      const timeStr = t.due_datetime? new Date(t.due_datetime).toLocaleTimeString([], {hour:'2-digit', minute:'2-digit'}) : '';
      li.innerHTML = `
        <div class="task-row">
          <button class="priority-dot" data-priority="${t.priority}" aria-label="priorytet"></button>
          <div class="task-meta">
            <div class="task-title">${escapeHtml(t.title)}</div>
            <div class="task-time">${escapeHtml(timeStr)}</div>
          </div>
          <div class="task-actions">
            <button class="btn done">${t.done? 'Cofnij':'Zrobione'}</button>
            <button class="btn secondary toggle-desc">Szczegóły</button>
          </div>
        </div>
        <div class="task-desc">${escapeHtml(t.description)}</div>
      `;
      taskList.appendChild(li);
    });
    updatePriorityDots();
    updateSummary();
    updateCountdown();
  }

  function escapeHtml(str){ return (str||'').replace(/[&<>"']/g, function(m){ return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":"&#39;"}[m]; }); }

  function updatePriorityDots(){ taskList.querySelectorAll('.priority-dot').forEach(btn => { const p = btn.getAttribute('data-priority'); btn.style.background = p === '3' ? 'var(--blue-700)' : p === '2' ? 'var(--blue-500)' : 'var(--blue-200)'; }); }

  function updateSummary(){ const total = taskList.querySelectorAll('li.task').length; const done = taskList.querySelectorAll('li.task.done').length; summary.textContent = `${total} zadanie(ń), ${done} wykonane`; }

  // load tasks initially
  async function loadAndRender(){ const tasks = await fetchTasks(); renderTasks(tasks); }
  loadAndRender();

  // Toggle description & done (delegation)
  taskList.addEventListener('click', async (e)=>{
    if(e.target.classList.contains('toggle-desc')){
      const li = e.target.closest('li.task'); li.classList.toggle('expanded'); return;
    }
    if(e.target.classList.contains('done')){
      const li = e.target.closest('li.task');
      const id = li.getAttribute('data-id');
      const markDone = !li.classList.contains('done');
      await fetch(`/api/tasks/${id}/update/`, { method: 'POST', headers: {'Content-Type':'application/json','X-CSRFToken': getCsrfToken()}, body: JSON.stringify({done: markDone})});
      li.classList.toggle('done');
      e.target.textContent = li.classList.contains('done')? 'Cofnij':'Zrobione';
      updateSummary();
    }
  });

  // add task via API
  addForm.addEventListener('submit', async (e)=>{
    e.preventDefault();
    const title = document.getElementById('newTitle').value.trim();
    const time = document.getElementById('newTime').value || null;
    const priority = document.getElementById('newPriority').value;
    const desc = document.getElementById('newDesc').value.trim();
    if(!title) return;
    const payload = { title, description: desc, priority };
    if(time){
      // combine today's date with time and send ISO
      const today = new Date();
      const parts = time.split(':');
      today.setHours(parseInt(parts[0],10), parseInt(parts[1],10), 0, 0);
      payload.due_datetime = today.toISOString();
    }
    const res = await fetch('/api/tasks/', { method: 'POST', headers: {'Content-Type':'application/json','X-CSRFToken': getCsrfToken()}, body: JSON.stringify(payload)});
    if(res.ok){ loadAndRender(); addForm.reset(); }
  });

  // countdown and ICS (uses tasks from DOM)
  function parseTimeToDate(timeStr){
    if(!timeStr) return null;
    const parts = timeStr.split(':'); if(parts.length<2) return null; const d = new Date(); d.setHours(parseInt(parts[0],10)); d.setMinutes(parseInt(parts[1],10)); d.setSeconds(0); d.setMilliseconds(0); return d;
  }
  function findNextTask(){ const now = new Date(); let closest = null; document.querySelectorAll('#taskList li.task').forEach(li=>{ if(li.classList.contains('done')) return; const timeEl = li.querySelector('.task-time'); if(!timeEl) return; const d = parseTimeToDate(timeEl.textContent.trim()); if(!d) return; if(d.getTime() >= now.getTime()){ if(!closest || d.getTime() < closest.time.getTime()) closest = { el: li, time: d }; } }); return closest; }
  function formatRemaining(ms){ if(ms<=0) return '0s'; const totalSec = Math.floor(ms/1000); const h=Math.floor(totalSec/3600); const m=Math.floor((totalSec%3600)/60); const s=totalSec%60; return (h? h+'h ':'') + (m? m+'m ':'') + s+'s'; }
  function updateCountdown(){ const next = findNextTask(); if(!next){ countdownEl.textContent='Brak nadchodzących zadań'; return; } const remaining = next.time.getTime() - Date.now(); countdownEl.textContent = 'Do najbliższego zadania: ' + formatRemaining(remaining); }
  setInterval(updateCountdown,1000);

  // ICS generator using full ISO datetimes (UTC)
  function buildIcs(){
    const tasks = [];
    document.querySelectorAll('#taskList li.task').forEach(li=>{
      const title = (li.querySelector('.task-title')||{textContent:''}).textContent.trim();
      const timeStr = (li.querySelector('.task-time')||{textContent:''}).textContent.trim();
      const desc = (li.querySelector('.task-desc')||{textContent:''}).textContent.trim();
      if(!timeStr) return; // tasks without time are skipped in this simple exporter
      // we assume tasks in DOM are from today's date
      const now = new Date(); const parts = timeStr.split(':'); const dt = new Date(now.getFullYear(), now.getMonth(), now.getDate(), parseInt(parts[0],10), parseInt(parts[1],10), 0);
      tasks.push({ title, desc, date: dt.toISOString() });
    });
    if(tasks.length===0) return null;
    let ics = 'BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//Youghplanner//EN\r\nCALSCALE:GREGORIAN\r\n';
    tasks.forEach((t,i)=>{
      const dt = new Date(t.date);
      const toIcs = (d)=> d.toISOString().replace(/[-:]/g,'').replace(/\.\d{3}Z$/,'Z');
      const dtstart = toIcs(dt);
      const dtend = toIcs(new Date(dt.getTime()+60*60*1000));
      const uid = `yough-${Date.now()}-${i}`;
      const summary = t.title.replace(/[\n,]/g,' ');
      const description = t.desc.replace(/\n/g,'\\n').replace(/,/g,' ');
      ics += 'BEGIN:VEVENT\r\n';
      ics += `UID:${uid}\r\n`;
      ics += `DTSTAMP:${toIcs(new Date())}\r\n`;
      ics += `DTSTART:${dtstart}\r\n`;
      ics += `DTEND:${dtend}\r\n`;
      ics += `SUMMARY:${summary}\r\n`;
      if(description) ics += `DESCRIPTION:${description}\r\n`;
      ics += 'END:VEVENT\r\n';
    });
    ics += 'END:VCALENDAR\r\n';
    return ics;
  }

  downloadBtn.addEventListener('click', async ()=>{
    const ics = buildIcs(); if(!ics) return alert('Brak zadań do eksportu'); try{ const blob = new Blob([ics],{type:'text/calendar;charset=utf-8'}); const url = URL.createObjectURL(blob); const a = document.createElement('a'); a.href=url; a.download='youghplanner-tasks.ics'; document.body.appendChild(a); a.click(); a.remove(); setTimeout(()=>URL.revokeObjectURL(url),1000); }catch(err){ console.error(err); const opened = window.open('data:text/calendar;charset=utf-8,' + encodeURIComponent(ics), '_blank'); if(!opened) alert('Przeglądarka zablokowała otwarcie nowej karty.'); }
  });

  // CSRF helper for Django
  function getCsrfToken(){
    const name='csrftoken';
    const cookies=document.cookie.split(';').map(c=>c.trim());
    for(const c of cookies){ if(c.startsWith(name+'=')) return decodeURIComponent(c.split('=')[1]); }
    return '';
  }

})();
