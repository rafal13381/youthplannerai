// server.js - Wymaga Node.js i Express.js
const express = require('express');
const fs = require('fs');
const path = require('path');
const app = express();
const PORT = 3000;
const TASKS_FILE = path.join(__dirname, 'tasks.json'); // Ścieżka do pliku JSON

// Middleware do parsowania JSON z ciała żądania
app.use(express.json()); 

// Serwowanie plików statycznych (index.html, style.css, tasks.js itp.)
app.use(express.static(path.join(__dirname))); 

// --- ENDPOINTY API ---

// 1. Endpoint do ładowania zadań (GET /api/tasks)
app.get('/api/tasks', (req, res) => {
    try {
        // Próba odczytu pliku tasks.json
        const data = fs.readFileSync(TASKS_FILE, 'utf8');
        res.json(JSON.parse(data));
    } catch (error) {
        // Zwróć pustą listę, jeśli plik nie istnieje (ENOENT) lub jest błąd parsowania
        if (error.code === 'ENOENT') {
            console.log("Plik tasks.json nie istnieje. Zwracam pustą listę.");
            res.json([]);
        } else {
            console.error("Błąd ładowania tasks.json:", error);
            res.status(500).json([]); // Błąd serwera
        }
    }
});

// 2. Endpoint do zapisywania zadań (POST /api/tasks)
app.post('/api/tasks', (req, res) => {
    const newTasks = req.body; // Odbieramy nową listę zadań z frontendu
    
    // Zapisujemy nową listę do pliku tasks.json (formatowanie z wcięciem 2)
    fs.writeFile(TASKS_FILE, JSON.stringify(newTasks, null, 2), 'utf8', (err) => {
        if (err) {
            console.error("Błąd zapisu tasks.json:", err);
            return res.status(500).json({ message: 'Błąd serwera podczas zapisu pliku.' });
        }
        res.status(200).json({ message: 'Zadania zostały zapisane pomyślnie w tasks.json.' });
    });
});

// Uruchomienie serwera
app.listen(PORT, () => {
    console.log(`Serwer działa na http://localhost:${PORT}`);
    console.log(`Otwórz aplikację w przeglądarce, używając adresu: http://localhost:${PORT}/index.html`);
});