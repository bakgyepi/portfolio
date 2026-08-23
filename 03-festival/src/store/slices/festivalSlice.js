import { createSlice } from '@reduxjs/toolkit';
import { getTodayLabel } from '../../utils/dateUtils';

// 지도 목업 좌표계 기준 정적 존/스테이지 메타데이터 (x, y는 % 단위)
const ZONES = [
  { id: 'stage-main', type: 'stage', name: 'MAIN', code: 'STAGE 01', x: 30, y: 20 },
  { id: 'stage-forest', type: 'stage', name: 'FOREST', code: 'STAGE 02', x: 70, y: 55 },
  { id: 'zone-food', type: 'food', name: '푸드존', truckCount: 12, x: 50, y: 75 },
  { id: 'zone-event', type: 'event', name: '이벤트존', desc: '스터디존', x: 80, y: 30 },
  { id: 'wc-1', type: 'wc', name: '화장실', x: 20, y: 40 },
  { id: 'wc-2', type: 'wc', name: '화장실', x: 65, y: 15 },
  { id: 'medical', type: 'medical', name: '의무실', x: 40, y: 60 },
];

const initialState = {
  name: "FIELD NOISE '26",
  // 앱을 켠 날짜가 항상 "오늘"로 표시됨 (store 생성 시 1회 계산)
  dateLabel: getTodayLabel(),
  venue: '들녘 공원',
  openHour: '11:00',
  closeHour: '22:00',
  gate: 'B',
  zones: ZONES,
  emergencyNotice: {
    active: true,
    level: 'urgent',
    message: '우천 — 우비 배부 중. 메인 17:00 30분 지연.',
  },
};

const festivalSlice = createSlice({
  name: 'festival',
  initialState,
  reducers: {
    setEmergencyNotice(state, action) {
      state.emergencyNotice = { ...state.emergencyNotice, ...action.payload, active: true };
    },
    clearEmergencyNotice(state) {
      state.emergencyNotice.active = false;
    },
  },
});

export const { setEmergencyNotice, clearEmergencyNotice } = festivalSlice.actions;
export default festivalSlice.reducer;
