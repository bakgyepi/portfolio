// src/utils/dateUtils.js
//
// 포트폴리오 데모용 유틸입니다.
// - 행사 일자는 앱을 켠 "오늘"로 항상 고정되어 보이도록 합니다.
// - 공연 시작/종료 시간은 'HH:mm' 문자열로 저장해두고,
//   화면에 보여줄 때만 "오늘 날짜 + 고정 시간"으로 합쳐서 계산합니다.
//   → 매일 같은 시간대에 접속하면 항상 같은 진행 상태(종료/NOW/예정)를 재현할 수 있습니다.

const WEEKDAY_KR = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

/** 오늘 날짜를 'M.D SAT' 형식으로 반환 (티켓 헤더용) */
export function getTodayLabel() {
  const now = new Date();
  const weekday = WEEKDAY_KR[now.getDay()];
  return `${now.getMonth() + 1}.${now.getDate()} ${weekday}`;
}

/** 오늘 날짜 + 고정된 'HH:mm' 시간을 합쳐 실제 Date 객체로 변환 */
export function todayAt(hhmm) {
  const [hour, minute] = hhmm.split(':').map(Number);
  const now = new Date();
  return new Date(
    now.getFullYear(),
    now.getMonth(),
    now.getDate(),
    hour,
    minute,
    0,
    0
  );
}

/**
 * 시작/종료 시간(HH:mm, 매일 고정)을 현재 시각과 비교해
 * 'ended' | 'now' | 'upcoming' 상태를 계산합니다.
 */
export function getPerformanceStatus(startTime, endTime) {
  const now = new Date();
  const start = todayAt(startTime);
  const end = todayAt(endTime);
  if (now < start) return 'upcoming';
  if (now >= start && now < end) return 'now';
  return 'ended';
}

/** yyyy-mm-dd 형식의 오늘 날짜 (주문번호 등 날짜 기반 키 생성용) */
export function getTodayISODate() {
  const now = new Date();
  const mm = String(now.getMonth() + 1).padStart(2, '0');
  const dd = String(now.getDate()).padStart(2, '0');
  return `${now.getFullYear()}-${mm}-${dd}`;
}
