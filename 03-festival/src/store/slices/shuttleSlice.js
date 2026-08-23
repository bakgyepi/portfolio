import { createSlice } from '@reduxjs/toolkit';

const initialState = {
  reservationId: 'S-0164',
  route: '잠실역 4번 출구 → 행사장',
  // 'HH:mm' 고정값. 화면에서 표시할 때 오늘 날짜와 합쳐 사용합니다 (dateUtils.todayAt 참고)
  departureTime: '16:40',
  boardingPoint: '잠실역 4번 출구',
  reminderMinutesBefore: 10,
};

const shuttleSlice = createSlice({
  name: 'shuttle',
  initialState,
  reducers: {
    setReminder(state, action) {
      state.reminderMinutesBefore = action.payload;
    },
  },
});

export const { setReminder } = shuttleSlice.actions;
export default shuttleSlice.reducer;
