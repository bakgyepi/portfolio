import { useState } from 'react';
import { VERSES, todayIndex } from '../data/verses';

export default function DailyVerse({ onBack }) {
  const today = todayIndex();
  const [index, setIndex] = useState(today);
  const [showEn, setShowEn] = useState(false);
  const verse = VERSES[index];

  const now = new Date();
  const dateLabel = `${now.getFullYear()}년 ${now.getMonth() + 1}월 ${now.getDate()}일`;

  const showAnother = () => {
    let next = index;
    while (next === index) next = Math.floor(Math.random() * VERSES.length);
    setIndex(next);
    setShowEn(false);
  };

  return (
    <div className="page">
      <p className="page-eyebrow">{index === today ? dateLabel : '다른 말씀'}</p>
      <h2 className="page-title">오늘의 법구</h2>

      <blockquote className="verse-card">
        <span className="verse-mark">☸</span>
        <p className="verse-text">{verse.ko}</p>
        <cite className="verse-cite">법구경 제{verse.no}게</cite>
      </blockquote>

      <button className="text-btn" onClick={() => setShowEn((v) => !v)}>
        {showEn ? '영문 닫기' : '영문으로 보기'}
      </button>
      {showEn && (
        <p className="verse-en">
          {verse.en}
          <span className="verse-en-cite">— Dhammapada {verse.no}, tr. Bhikkhu Sujato</span>
        </p>
      )}

      <div className="page-actions">
        <button className="page-btn secondary" onClick={showAnother}>다른 말씀 보기</button>
        <button className="page-btn" onClick={onBack}>대화로 돌아가기</button>
      </div>
    </div>
  );
}
