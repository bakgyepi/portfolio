import { createSlice } from '@reduxjs/toolkit';
import { getPerformanceStatus } from '../../utils/dateUtils';

// startTime/endTime은 'HH:mm' 문자열로 고정
// -> 매일 같은 시간에 접속하면 같은 진행 상태(종료/NOW/예정)가 재현
const BASE_LINEUP = [
  { id: 'p0', stageId: 'stage-main', artist: '입장 & 뮤직비디오', startTime: '08:00', endTime: '09:50' },
  { id: 'p1', stageId: 'stage-main', artist: '데이브레이크', startTime: '10:00', endTime: '11:10' },
  { id: 'p2', stageId: 'stage-main', artist: '리도어', startTime: '12:10', endTime: '13:30' },
  { id: 'p3', stageId: 'stage-main', artist: '실리카겔', startTime: '14:30', endTime: '15:50' },
  { id: 'p4', stageId: 'stage-forest', artist: '새소년', startTime: '16:30', endTime: '17:40' },
  { id: 'p5', stageId: 'stage-main', artist: '술탄 오브 더 디스코', startTime: '18:20', endTime: '19:20', },
  { id: 'p6', stageId: 'stage-main', artist: '혁오', startTime: '19:50', endTime: '21:00', headline: true },
];

const initialState = {
  items: BASE_LINEUP,
  reminders: ['p3'], // 알림 ON 처리된 공연 id 목록
};

const lineupSlice = createSlice({
  name: 'lineup',
  initialState,
  reducers: {
    toggleReminder(state, action) {
      const id = action.payload;
      state.reminders = state.reminders.includes(id)
        ? state.reminders.filter((r) => r !== id)
        : [...state.reminders, id];
    },
  },
});

// 저장된 시간(startTime/endTime)은 고정값,
// status(ended/now/upcoming)는 컴포넌트가 조회하는 시점의 실제 시각과 비교
export const selectLineupWithStatus = (state) =>
  state.lineup.items.map((p) => ({
    ...p,
    status: getPerformanceStatus(p.startTime, p.endTime),
    reminderOn: state.lineup.reminders.includes(p.id),
  }));

export const { toggleReminder } = lineupSlice.actions;
export default lineupSlice.reducer;
