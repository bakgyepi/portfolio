import { useEffect, useRef, useState } from 'react';

export default function ChatInput({ onSend, disabled }) {
  const [text, setText] = useState('');
  const [expanded, setExpanded] = useState(false);
  const textareaRef = useRef(null);
  const singleLineHeight = useRef(null);

  useEffect(() => {
    if (textareaRef.current) {
      singleLineHeight.current = textareaRef.current.scrollHeight;
    }
  }, []);

  const autoResize = () => {
    const el = textareaRef.current;
    if (!el) return;
    el.style.height = 'auto';
    el.style.height = `${el.scrollHeight}px`;
    setExpanded(el.scrollHeight > (singleLineHeight.current ?? el.scrollHeight));
  };

  const handleChange = (e) => {
    setText(e.target.value);
    autoResize();
  };

  const handleKeyDown = (e) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      submit();
    }
  };

  const submit = () => {
    const trimmed = text.trim();
    if (!trimmed || disabled) return;
    onSend(trimmed);
    setText('');
    setExpanded(false);
    if (textareaRef.current) {
      textareaRef.current.style.height = 'auto';
    }
  };

  return (
    <div className="input-area">
      <div className={`input-row${expanded ? ' expanded' : ''}`}>
        <textarea
          ref={textareaRef}
          className="input-textarea"
          value={text}
          onChange={handleChange}
          onKeyDown={handleKeyDown}
          placeholder="마음속 고민을 말씀해 주세요..."
          disabled={disabled}
          rows={1}
        />
        <button
          className="send-btn"
          onClick={submit}
          disabled={disabled || !text.trim()}
          aria-label="전송"
        >
          ↑
        </button>
      </div>
      <p className="input-hint">Enter로 전송 · Shift+Enter로 줄바꿈</p>
    </div>
  );
}
