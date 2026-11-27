import { useState } from 'react';

export default function Message({ role, content, sources, streaming }) {
  const [showSources, setShowSources] = useState(false);

  return (
    <div className={`message ${role}`}>
      <div className={`bubble${streaming ? ' streaming' : ''}`}>
        {content}
      </div>

      {sources && sources.length > 0 && (
        <div className="sources">
          <button
            className="sources-toggle"
            onClick={() => setShowSources(v => !v)}
          >
            📖 참고 경전 {showSources ? '▲' : '▼'}
          </button>
          {showSources && (
            <div className="sources-list">
              {sources.map((s, i) => (
                <span key={i}>• {s}</span>
              ))}
            </div>
          )}
        </div>
      )}
    </div>
  );
}
