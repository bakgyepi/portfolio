import { useEffect } from 'react';

const MENU_ITEMS = [
  {
    id: 'new-chat',
    icon: '✦',
    label: '새 대화 시작',
    description: '대화 내용을 초기화합니다',
  },
  {
    id: 'verse',
    icon: '☸',
    label: '오늘의 법구',
    description: '오늘의 부처님 말씀을 만나보세요',
  },
  {
    id: 'about',
    icon: '🪷',
    label: '이 서비스에 대하여',
    description: '붓다톡 소개 및 경전 출처 안내',
  },
];

export default function SlideMenu({ open, onClose, onSelect, currentView }) {
  useEffect(() => {
    const handleKey = (e) => {
      if (e.key === 'Escape') onClose();
    };
    if (open) document.addEventListener('keydown', handleKey);
    return () => document.removeEventListener('keydown', handleKey);
  }, [open, onClose]);

  return (
    <>
      <div
        className={`menu-overlay${open ? ' visible' : ''}`}
        onClick={onClose}
        aria-hidden="true"
      />
      <nav className={`slide-menu${open ? ' open' : ''}`} aria-label="메뉴">

        <ul className="slide-menu-list">
          {MENU_ITEMS.map((item) => (
            <li key={item.id}>
              <button
                className={`slide-menu-item${currentView === item.id ? ' active' : ''}`}
                aria-current={currentView === item.id ? 'page' : undefined}
                onClick={() => {
                  onSelect?.(item.id);
                  onClose();
                }}
              >
                <span className="slide-menu-item-icon">{item.icon}</span>
                <span className="slide-menu-item-text">
                  <span className="slide-menu-item-label">{item.label}</span>
                  <span className="slide-menu-item-desc">{item.description}</span>
                </span>
              </button>
            </li>
          ))}
        </ul>

        <div className="slide-menu-footer">
          경전에 근거한 부처님의 말씀을 전합니다
        </div>
      </nav>
    </>
  );
}
