import { useState, useRef } from 'react';
import ChatWindow from './components/ChatWindow';
import ChatInput from './components/ChatInput';
import SlideMenu from './components/SlideMenu';
import DailyVerse from './components/DailyVerse';
import About from './components/About';
import './App.css';

// 백엔드 주소만 넣습니다. API 키는 절대 VITE_ 변수에 넣지 마세요 (빌드 결과물에 공개됨).
const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:8001';

export default function App() {
  const [messages, setMessages] = useState([]);
  const [isStreaming, setIsStreaming] = useState(false);
  const [streamingText, setStreamingText] = useState('');
  const [menuOpen, setMenuOpen] = useState(false);
  const [view, setView] = useState('chat'); // 'chat' | 'verse' | 'about'
  const pendingSources = useRef([]);
  const abortRef = useRef(null);

  // 새 대화: 진행 중인 응답을 끊고 대화 내용을 비운 뒤 채팅 화면으로
  const startNewChat = () => {
    abortRef.current?.abort();
    abortRef.current = null;
    pendingSources.current = [];
    setMessages([]);
    setIsStreaming(false);
    setStreamingText('');
    setView('chat');
  };

  const handleMenuSelect = (id) => {
    if (id === 'new-chat') startNewChat();
    else setView(id);
  };

  const sendMessage = async (text) => {
    const history = messages.map(({ role, content }) => ({ role, content }));

    setMessages(prev => [...prev, { role: 'user', content: text }]);
    setIsStreaming(true);
    setStreamingText('');
    pendingSources.current = [];

    const controller = new AbortController();
    abortRef.current = controller;

    try {
      const response = await fetch(`${API_URL}/chat/stream`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ message: text, session_id: 'react', history }),
        signal: controller.signal,
      });

      if (!response.ok) {
        throw new Error(
          response.status === 429
            ? '요청이 너무 많습니다. 잠시 후 다시 시도해 주세요.'
            : `서버 응답 오류 (${response.status})`
        );
      }

      const reader = response.body.getReader();
      const decoder = new TextDecoder();
      let buffer = '';
      let fullText = '';

      while (true) {
        const { done, value } = await reader.read();
        if (done) break;

        buffer += decoder.decode(value, { stream: true });
        const lines = buffer.split('\n');
        buffer = lines.pop();

        for (const line of lines) {
          if (!line.startsWith('data: ')) continue;
          const data = JSON.parse(line.slice(6));

          if (data.type === 'sources') {
            pendingSources.current = data.sources;
          } else if (data.type === 'token') {
            fullText += data.token;
            setStreamingText(fullText);
          } else if (data.type === 'done') {
            setMessages(prev => [...prev, {
              role: 'assistant',
              content: fullText,
              sources: pendingSources.current,
            }]);
            setIsStreaming(false);
            setStreamingText('');
          } else if (data.type === 'error') {
            setMessages(prev => [...prev, {
              role: 'assistant',
              content: `오류가 발생했습니다: ${data.message}`,
              sources: [],
            }]);
            setIsStreaming(false);
            setStreamingText('');
          }
        }
      }
    } catch (err) {
      // 새 대화 시작으로 끊은 요청은 오류로 표시하지 않음
      if (err.name === 'AbortError') return;
      setMessages(prev => [...prev, {
        role: 'assistant',
        content: `서버 연결에 문제가 생겼습니다. 서버가 깨어나는 중이면 30초쯤 뒤 다시 시도해 주세요. (${err.message})`,
        sources: [],
      }]);
      setIsStreaming(false);
      setStreamingText('');
    }
  };

  return (
    <div className="app">
      <SlideMenu
        open={menuOpen}
        onClose={() => setMenuOpen(false)}
        onSelect={handleMenuSelect}
        currentView={view}
      />

      <header className="header">
        <button className="menu-btn" onClick={() => setMenuOpen(true)} aria-label="메뉴 열기">
          ☰
        </button>
        <div className="header-title">🪷 붓다톡</div>
      </header>

      {view === 'chat' && (
        <>
          <ChatWindow
            messages={messages}
            streamingMsg={streamingText}
            isStreaming={isStreaming}
          />
          <ChatInput onSend={sendMessage} disabled={isStreaming} />
        </>
      )}
      {view === 'verse' && <DailyVerse onBack={() => setView('chat')} />}
      {view === 'about' && <About onBack={() => setView('chat')} />}
    </div>
  );
}
