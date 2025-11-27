// ai.js (WERSJA ZModyfikowana DLA DATY)
// ---

// Funkcja pomocnicza do uzyskania daty na podstawie słowa kluczowego
function getDateFromKeyword(keyword) {
    const today = new Date();
    const dayNames = ['niedzielę', 'poniedziałek', 'wtorek', 'środę', 'czwartek', 'piątek', 'sobotę'];
    const lower = keyword.toLowerCase();
    
    let targetDate = new Date(today);
    
    if (lower.includes('jutro')) {
        targetDate.setDate(today.getDate() + 1);
    } else if (lower.includes('pojutrze')) {
        targetDate.setDate(today.getDate() + 2);
    } else {
        // Logika dla dni tygodnia
        const targetDayIndex = dayNames.findIndex(day => lower.includes(day));
        if (targetDayIndex !== -1) {
            const currentDayIndex = today.getDay(); // 0 (niedziela) do 6 (sobota)
            let daysToAdd = targetDayIndex - currentDayIndex;
            
            // Jeśli dzień jest dzisiaj lub minął, dodaj 7 dni
            if (daysToAdd <= 0) {
                daysToAdd += 7;
            }
            
            targetDate.setDate(today.getDate() + daysToAdd);
        } else {
            return ''; // Brak rozpoznanej daty
        }
    }
    
    const pad = num => num < 10 ? '0' + num : num;
    return `${targetDate.getFullYear()}-${pad(targetDate.getMonth() + 1)}-${pad(targetDate.getDate())}`;
}

// Funkcja analizująca wiadomość i wyodrębniająca zadanie
function parseTaskFromMessage(msg) {
  let title = msg.trim();
  let time = '';
  let date = ''; // DODANO POLE DATY
  let priority = 2; // Domyślny priorytet

  // 1. Detekcja i usuwanie daty (np. w środę, jutro)
  const dateKeywords = /(w\s*poniedzia(ł|l)ek|we\s*wtorek|w\s*środ(ę|e)|w\s*czwartek|w\s*piątek|w\s*sobot(ę|e)|w\s*niedziel(ę|e)|jutro|pojutrze)/i;
  const dateMatch = title.match(dateKeywords);

  if (dateMatch) {
    date = getDateFromKeyword(dateMatch[0]);
    // Usuń frazę datową z wiadomości
    title = title.replace(dateMatch[0], ' ').trim(); 
  }

  // 2. Detekcja i usuwanie czasu (np. o 18:00, na 15:30)
  const timeRegex = /(o|na)\s*(\d{1,2}(:\d{2})?)/i;
  const timeMatch = title.match(timeRegex);

  if (timeMatch) {
    let rawTime = timeMatch[2];
    if (rawTime.includes(':')) {
      time = rawTime.padStart(5, '0');
    } else {
      time = rawTime.padStart(2, '0') + ':00';
    }
    // Usuń frazę czasową z wiadomości
    title = title.replace(timeMatch[0], ' ').trim(); 
  } else {
    // Detekcja ogólnej pory dnia (np. rano, wieczorem)
    const lower = title.toLowerCase();
    if (lower.includes('rano')) {
      time = '09:00';
    } else if (lower.includes('po południu')) {
      time = '15:00';
    } else if (lower.includes('wieczorem')) {
      time = '19:00';
    } else if (lower.includes('późno')) {
      time = '21:00';
    }
  }

  // 3. CZYSZCZENIE ZDAŃ (usunięcie słów wprowadzających)
  
  // Usuwamy słowa wprowadzające na początku wiadomości (chcę, muszę, żeby, itd.)
  const introRegex = /^(chcę|muszę|żeby|dodaj|zapisz|przypomnij mi|ustaw|chce|zrobić|pojechać|iść|zrobic|pojsc|mam)\s*/i;
  title = title.replace(introRegex, ' ').trim();

  // Usuwamy inne, zbędne słowa i ich warianty
  title = title.replace(/(mam|dodaj|zapisz|przypomnij mi|ustaw)\s*/i, ' ').trim();

  // Finalna normalizacja: usuwamy nadmiarowe spacje i usuwamy spacje na końcach
  title = title.replace(/\s\s+/g, ' ').trim(); 

  // 4. WERYFIKACJA: Sprawdzamy minimalną długość tytułu PO CZYSZCZENIU
  if (title.length < 3 && !title.includes('spotkanie') && !title.includes('wizytę') && !title.includes('obiad')) {
      return null;
  }
  
  // ZWRACAMY DATĘ
  return { title: title, time: time, date: date, priority: priority };
}


// Główna funkcja AI
function sendAIMessage() {
  const msg = document.getElementById("ai_input").value.trim();
  const manualDate = document.getElementById("ai_date").value.trim(); // POBRANIE MANUALNEJ DATY
  const responseEl = document.getElementById("ai_response");
  if (!msg) return;
  
  responseEl.textContent = "Analizuję: " + msg;
  
  // --- LOGIKA: DODAWANIE ZADANIA ---
  const parsedTask = parseTaskFromMessage(msg);
  
  // Sprawdzamy, czy funkcja addTask jest dostępna (z tasks.js)
  if (parsedTask && typeof addTask === 'function') {
    
    // NADPISANIE DATY PRZEZ MANUALNĄ DATĘ (jeśli została wprowadzona)
    if (manualDate) {
        parsedTask.date = manualDate;
    }
    
    setTimeout(() => {
        let response = `✅ Zadanie główne: "${parsedTask.title}" (Data: ${parsedTask.date || 'Dzisiaj'} ${parsedTask.time || 'bez godziny'}).`;
        
        // 1. Dodajemy zadanie główne (np. Sprawdzian z historii)
        addTask(parsedTask.title, parsedTask.time, parsedTask.priority, '', parsedTask.date); 
        
        // --- LOGIKA NAUKI Z WYPRZEDZENIEM ---
        
        // Funkcja pomocnicza do liczenia daty wstecz
        const getPreviousDay = (baseDateStr, days) => {
            if (!baseDateStr) return '';
            const [year, month, day] = baseDateStr.split('-').map(Number);
            const dateObj = new Date(year, month - 1, day);
            dateObj.setDate(dateObj.getDate() - days);
            const pad = num => num < 10 ? '0' + num : num;
            return `${dateObj.getFullYear()}-${pad(dateObj.getMonth() + 1)}-${pad(dateObj.getDate())}`;
        };
        
        // Kontynuacja dodawania zadań wstecz tylko jeśli data została ustalona
        if (parsedTask.date) {
            
            // 2. Dodajemy zadanie na 2 dni wcześniej
            const dateTwoDays = getPreviousDay(parsedTask.date, 2);
            const titleTwoDays = `Nauka-zadanie (2 dni wcześniej): ${parsedTask.title}`;
            addTask(titleTwoDays, '18:00', 3, 'Zaplanuj czas na powtórkę i naukę z wyprzedzeniem.', dateTwoDays); 
            response += `<br>✅ Dodano: "${titleTwoDays}" (Data: ${dateTwoDays || 'Nieznana'}, Priorytet Wysoki).`;
            
            // 3. Dodajemy zadanie na 1 dzień wcześniej
            const dateOneDay = getPreviousDay(parsedTask.date, 1);
            const titleOneDay = `Nauka-zadanie (1 dzień wcześniej): ${parsedTask.title}`;
            addTask(titleOneDay, '18:00', 3, 'Ostatnie powtórzenie i utrwalenie materiału.', dateOneDay);
            response += `<br>✅ Dodano: "${titleOneDay}" (Data: ${dateOneDay || 'Nieznana'}, Priorytet Wysoki).`;
        }
        
        responseEl.innerHTML = response;
        document.getElementById("ai_input").value = "";
        document.getElementById("ai_date").value = ""; // WYCZYŚĆ POLE DATY
    }, 800);
    return;
  }
  
  // Jeśli z jakiegoś powodu parsing nie zadziałał (np. za krótki tytuł)
  setTimeout(() => {
    responseEl.textContent = "Nie udało się rozpoznać zadania. Wpisz pełniejszą nazwę zadania, np. 'Sprawdzian z fizyki we wtorek'.";
    document.getElementById("ai_input").value = "";
    document.getElementById("ai_date").value = ""; // WYCZYŚĆ POLE DATY
  }, 800);
}