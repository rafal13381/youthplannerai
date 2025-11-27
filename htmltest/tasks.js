// tasks.js - WERSJA Z OBSŁUGĄ DATY I KOMUNIKACJĄ Z SERWEREM NA /api/tasks

let tasks = [];
// Usunięto: const STORAGE_KEY = 'yougthplanner_tasks'; 
// Teraz dane są zarządzane przez backend (server.js)

function pad(num) {
  return num < 10 ? '0' + num : num;
}

// Funkcja pomocnicza do formatowania daty (np. 2025-11-22 -> 22.11.2025)
function formatDate(dateString) {
    if (!dateString) return 'Dzisiaj'; 
    // Sprawdzenie, czy data jest w formacie YYYY-MM-DD
    const parts = dateString.split('-');
    if (parts.length === 3) {
        const [year, month, day] = parts;
        return `${day}.${month}.${year}`;
    }
    return dateString; // Zwróć niezmienione, jeśli format jest nieznany
}

// ⚠️ ZMIANA: Funkcja zapisująca (wysyła dane do serwera /api/tasks POST)
function saveTasks() {
    // Wysyłanie aktualnej listy zadań do serwera
    fetch('/api/tasks', {
        method: 'POST', 
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(tasks),
    })
    .then(response => {
        if (!response.ok) {
            console.error('Błąd zapisu zadań na serwerze', response.statusText);
            return;
        }
        console.log('Zadania zapisane na serwerze.');
    })
    .catch(error => {
        console.error('Błąd połączenia z serwerem (POST):', error);
        // Sugestia dla użytkownika, że serwer Node.js jest wyłączony
        const countdownEl = document.getElementById('countdown');
        if (countdownEl) countdownEl.textContent = 'BŁĄD ZAPISU: Upewnij się, że serwer Node.js działa (node server.js).';
    });
}

// Funkcja dodająca zadanie
function addTask(title, time = '', priority = 2, description = '', date = '') {
  // Jeśli data jest pusta, używamy dzisiejszej daty w formacie YYYY-MM-DD
  if (!date) {
    const today = new Date();
    date = `${today.getFullYear()}-${pad(today.getMonth() + 1)}-${pad(today.getDate())}`;
  }
    
  const newTask = {
    id: Date.now(), 
    title: title,
    time: time,
    priority: priority,
    description: description,
    date: date, 
    done: false
  };
  tasks.push(newTask);
  saveTasks();
  renderTasks();
}

// Funkcja do oznaczania zadania jako zrobione/cofnięte
function toggleDone(id, done) {
  const taskIndex = tasks.findIndex(t => t.id === id);
  if (taskIndex !== -1) {
    tasks[taskIndex].done = done;
    saveTasks();
    renderTasks();
  }
}

// --- FUNKCJE RENDERUJĄCE I POMOCNICZE ---

function createTaskElement(task) {
    const li = document.createElement('li');
    li.className = 'task' + (task.done ? ' done' : '');
    li.setAttribute('data-id', task.id);
    
    let dateDisplay = formatDate(task.date);
    
    // Sprawdzamy, czy data jest na dziś
    const today = new Date();
    const todayStr = `${today.getFullYear()}-${pad(today.getMonth() + 1)}-${pad(today.getDate())}`;
    if (task.date === todayStr) {
        dateDisplay = 'Dzisiaj';
    }

    li.innerHTML = `
      <div class="task-row">
        <button class="priority-dot" data-priority="${task.priority}" aria-label="priorytet"></button> 
        <div class="task-meta">
          <div class="task-title">${task.title}</div>
          <div class="task-datetime">${dateDisplay} ${task.time ? '| ' + task.time : ''}</div>
        </div>
        <div class="task-actions">
          <button class="btn done-btn">${task.done ? 'Cofnij' : 'Zrobione'}</button>
          <button class="btn secondary toggle-desc">Szczegóły</button>
          <button class="btn secondary delete-btn">Usuń</button>
        </div>
      </div>
      <div class="task-desc">${task.description || 'Brak opisu.'}</div>
    `;
    return li;
}

// Render all tasks
function renderTasks() {
    const taskList = document.getElementById('taskList');
    if (!taskList) return; 

    taskList.innerHTML = '';
    
    // Sortowanie: Priorytet > Data > Czas
    tasks.sort((a, b) => {
        if (b.priority !== a.priority) return b.priority - a.priority;
        if (a.date && b.date && a.date.localeCompare(b.date) !== 0) return a.date.localeCompare(b.date);
        if (!a.time && b.time) return 1;
        if (a.time && !b.time) return -1;
        if (!a.time && !b.time) return 0;
        return a.time.localeCompare(b.time);
    });

    tasks.forEach(task => {
        const li = createTaskElement(task);
        taskList.appendChild(li);
    });
    
    updateSummary(); 
    updateCountdown(); 
}

function updateSummary() {
    const summary = document.getElementById('summary');
    if (!summary) return;
    const total = tasks.length;
    const done = tasks.filter(t => t.done).length;
    summary.textContent = `${total} zadanie(ń), ${done} wykonane`;
}

// ⚠️ ZMIANA: Funkcja ładowania zadań (pobiera dane z serwera /api/tasks GET)
function loadTasks() {
  fetch('/api/tasks')
    .then(response => {
        if (response.ok) return response.json();
        // Rzucenie błędu w przypadku problemu z odpowiedzią HTTP (np. 404, 500)
        throw new Error('Nie udało się załadować zadań z serwera. Status: ' + response.status);
    })
    .then(data => {
        tasks = data;
        // Upewniamy się, że zadania mają pole date (dla starszych zadań z jsona)
        const today = new Date();
        const todayStr = `${today.getFullYear()}-${pad(today.getMonth() + 1)}-${pad(today.getDate())}`;
        tasks.forEach(task => {
            if (!task.date) task.date = todayStr;
            // Dodajemy id jeśli brakuje (dla starszych zadań)
            if (!task.id) task.id = Date.now() + Math.floor(Math.random() * 10000); 
        });
        renderTasks();
    })
    .catch(error => {
        console.error("Błąd ładowania zadań (serwer):", error);
        tasks = []; // Ustawia pustą listę zadań na wypadek nieudanego połączenia
        renderTasks();
        const countdownEl = document.getElementById('countdown');
        // Wyświetlanie komunikatu o błędzie połączenia na interfejsie
        if (countdownEl) countdownEl.textContent = 'BŁĄD ŁADOWANIA: Nie można połączyć się z serwerem zadań. Uruchom node server.js.';
    });
}

// Funkcja odpowiedzialna za kalendarz ICS (eksport)
function createICS() {
  let ics = 'BEGIN:VCALENDAR\r\n';
  ics += 'VERSION:2.0\r\n';
  ics += 'PRODID:-//Yougthplanner//Task Export v1.0//PL\r\n';

  const now = new Date();
  
  tasks.forEach(task => {
    if (!task.date) return;
    
    const [year, month, day] = task.date.split('-').map(Number);
    let startDT;
    let endDT;
    
    if (task.time) {
        const [hour, min] = task.time.split(':').map(Number);
        // Start: Data + Czas
        startDT = `${year}${pad(month)}${pad(day)}T${pad(hour)}${pad(min)}00`;
        // End: Dodajemy 1 godzinę do czasu (dla eventu)
        const endHour = hour + 1;
        endDT = `${year}${pad(month)}${pad(day)}T${pad(endHour)}${pad(min)}00`;
    } else {
        // Jeśli brak czasu, to jest wydarzenie całodzienne
        startDT = `${year}${pad(month)}${pad(day)}`;
        // W ICS dla całodziennych DTEND jest to Dzień+1
        const nextDay = new Date(year, month - 1, day);
        nextDay.setDate(nextDay.getDate() + 1);
        endDT = `${nextDay.getFullYear()}${pad(nextDay.getMonth() + 1)}${pad(nextDay.getDate())}`;
    }

    ics += 'BEGIN:VEVENT\r\n';
    ics += `UID:${task.id}@yougthplanner\r\n`;
    ics += `DTSTAMP:${now.getFullYear()}${pad(now.getMonth() + 1)}${pad(now.getDate())}T${pad(now.getHours())}${pad(now.getMinutes())}${pad(now.getSeconds())}Z\r\n`;
    ics += `DTSTART:${startDT}${task.time ? '' : 'Z'}\r\n`; // Z dla całodziennych
    ics += `DTEND:${endDT}${task.time ? '' : 'Z'}\r\n`;
    ics += `SUMMARY:${task.title.replace(/[,\\n]/g, ' ')}\r\n`;
    if (task.description) {
      ics += `DESCRIPTION:${task.description.replace(/\\n/g, '\\\\n').replace(/,/g, ' ')}\\r\\n`;
    }
    ics += 'END:VEVENT\r\n';
  });
  
  ics += 'END:VCALENDAR\r\n';
  return ics;
}

// Funkcja odliczania czasu do najbliższego zadania
function updateCountdown() {
  const countdownEl = document.getElementById('countdown');
  if (!countdownEl) return;

  const now = new Date();
  const todayStr = `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())}`;

  const upcoming = tasks
    .filter(t => !t.done && t.time && t.date === todayStr)
    .map(t => {
      const [h, m] = t.time.split(':');
      const d = new Date(now);
      d.setHours(parseInt(h), parseInt(m), 0, 0);
      return { task: t, date: d };
    })
    .filter(item => item.date.getTime() >= now.getTime())
    .sort((a, b) => a.date - b.date);

  if (upcoming.length === 0) {
    countdownEl.textContent = 'Brak nadchodzących zadań na dziś';
    return;
  }

  const nextTask = upcoming[0];
  const diff = nextTask.date.getTime() - now.getTime();
  const hours = Math.floor(diff / (1000 * 60 * 60));
  const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60));

  let timeString = '';
  if (hours > 0) {
    timeString += `${hours} godz. `;
  }
  timeString += `${minutes} min.`;

  countdownEl.textContent = `Następne zadanie ("${nextTask.task.title}") za: ${timeString}`;
}

// ------------------------------------------------------------------
// --- INICJALIZACJA I NASŁUCHIWANIE ZDARZEŃ ---
// ------------------------------------------------------------------

document.addEventListener('DOMContentLoaded', () => {
  // 💡 Najważniejsze: próba wczytania zadań przy starcie
  loadTasks();
  
  const countdownEl = document.getElementById('countdown');
  if (countdownEl) {
    // Aktualizacja co minutę
    setInterval(updateCountdown, 60000); 
  }

  // 1. Obsługa formularza "Dodaj zadanie"
  const addTaskForm = document.getElementById('addTaskForm');
  if (addTaskForm) {
    addTaskForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const newTitle = document.getElementById('newTitle').value.trim();
      const newTime = document.getElementById('newTime').value.trim();
      const newDate = document.getElementById('newDate').value.trim(); 
      const newPriority = parseInt(document.getElementById('newPriority').value) || 2;
      const newDescription = document.getElementById('newDesc').value.trim(); 

      if (newTitle) {
        addTask(newTitle, newTime, newPriority, newDescription, newDate);
        addTaskForm.reset();
      }
    });
  }

  // 2. Event Delegation dla listy zadań (Szczegóły, Zrobione, Usuń, Priorytet)
  const taskList = document.getElementById('taskList');
  if (taskList) {
    taskList.addEventListener('click', (e) => {
        const li = e.target.closest('li.task');
        if (!li) return;
        const taskId = parseInt(li.getAttribute('data-id'), 10);
        const task = tasks.find(t => t.id === taskId);
        if (!task) return;

        // Toggle description (Szczegóły)
        if (e.target.classList.contains('toggle-desc')) {
            li.classList.toggle('expanded'); 
            e.target.textContent = li.classList.contains('expanded') ? 'Zwiń' : 'Szczegóły';
        }

        // Toggle done status (Zrobione/Cofnij)
        if (e.target.classList.contains('done-btn')) {
            toggleDone(taskId, !task.done); 
        }

        // Delete task (Usuń)
        if (e.target.classList.contains('delete-btn')) {
            if (confirm(`Czy na pewno chcesz usunąć zadanie: "${task.title}"?`)) {
                tasks = tasks.filter(t => t.id !== taskId);
                saveTasks();
                renderTasks();
            }
        }
        
        // Change priority (Kropka)
        if (e.target.classList.contains('priority-dot')) {
            let currentPriority = task.priority;
            let newPriority = (currentPriority % 3) + 1; // 1->2, 2->3, 3->1
            task.priority = newPriority;
            saveTasks();
            renderTasks();
        }
    });
  }

  // 3. Obsługa Export ICS
  const exportButton = document.getElementById('downloadIcs');
  if (exportButton) {
    exportButton.addEventListener('click', () => {
      const icsData = createICS();
      const blob = new Blob([icsData], { type: 'text/calendar' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = 'yougthplanner_tasks.ics';
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      URL.revokeObjectURL(url);
    });
  }
});