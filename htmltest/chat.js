// Chat Widget
(function(){
  const chatButton = document.getElementById("chat-button");
  const chatContainer = document.getElementById("chat-container");
  const chatMessages = document.getElementById("chat-messages");
  const chatInput = document.getElementById("chat-input");
  const chatSend = document.getElementById("chat-send");

  if (!chatButton || !chatContainer) return;

  chatButton.onclick = function () {
    chatContainer.style.display = chatContainer.style.display === "flex" ? "none" : "flex";
  };

  function addMessage(text, sender) {
    const div = document.createElement("div");
    div.textContent = (sender === "user" ? "You: " : "Assistant: ") + text;
    div.style.background = sender === "user" ? "#e3f2fd" : "#f0f0f0";
    div.style.padding = "8px";
    div.style.borderRadius = "6px";
    div.style.marginBottom = "8px";
    chatMessages.appendChild(div);
    chatMessages.scrollTop = chatMessages.scrollHeight;
  }

  function sendChatMessage() {
    const msg = chatInput.value.trim();
    if (!msg) return;

    addMessage(msg, "user");
    chatInput.value = "";

    setTimeout(() => {
      // Simple AI responses
      let response = "I understand: " + msg;
      const lower = msg.toLowerCase();
      
      if (lower.includes('help') || lower.includes('pomoc')) {
        response = "Mogę pomóc Ci zaplanować zadania, przypomnieć o terminach i dać wskazówki dotyczące nauki!";
      } else if (lower.includes('task') || lower.includes('zadanie')) {
        response = "Użyj formularza powyżej, aby dodać nowe zadanie. Możesz ustawić priorytet i czas wykonania.";
      } else if (lower.includes('export') || lower.includes('eksport')) {
        response = "Możesz eksportować zadania jako JSON lub kalendarz ICS. Użyj przycisków pod listą zadań.";
      } else if (lower.includes('hello') || lower.includes('hi') || lower.includes('cześć')) {
        response = "Cześć! Jak mogę Ci dzisiaj pomóc w planowaniu?";
      }
      
      addMessage(response, "bot");
    }, 600);
  }

  chatSend.onclick = sendChatMessage;
  chatInput.onkeypress = function(e) {
    if (e.key === 'Enter') sendChatMessage();
  };
})();
