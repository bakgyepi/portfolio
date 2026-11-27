import { useEffect, useRef } from 'react';
import Message from './Message';

export default function ChatWindow({ messages, streamingMsg, isStreaming }) {
  const bottomRef = useRef(null);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages, streamingMsg]);

  const showTyping = isStreaming && streamingMsg === '';
  const showStreaming = isStreaming && streamingMsg !== '';

  return (
    <div className="chat-window">
      {messages.length === 0 && !isStreaming && (
        <div className="welcome">
          <span className="welcome-lotus">🪷</span>
          <p className="welcome-text">
            경전에 근거한 부처님의 말씀을 전해드립니다. <br />
            마음속 고민을 편히 물어보세요.
          </p>
        </div>
      )}

      {messages.map((msg, i) => (
        <Message
          key={i}
          role={msg.role}
          content={msg.content}
          sources={msg.sources}
          streaming={false}
        />
      ))}

      {showTyping && (
        <div className="typing-indicator">
          <span className="typing-dot" />
          <span className="typing-dot" />
          <span className="typing-dot" />
        </div>
      )}

      {showStreaming && (
        <Message
          role="assistant"
          content={streamingMsg}
          sources={null}
          streaming={true}
        />
      )}

      <div ref={bottomRef} />
    </div>
  );
}
