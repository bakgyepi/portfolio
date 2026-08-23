import { createSlice } from '@reduxjs/toolkit';

const initialState = {
  queueNumber: 23,
  waitingAhead: 5,
  estimatedMinutes: 12,
  eventName: '스터디존 VR 이벤트',
};

const eventReservationSlice = createSlice({
  name: 'eventReservation',
  initialState,
  reducers: {
    setQueue(state, action) {
      const { waitingAhead, estimatedMinutes } = action.payload;
      state.waitingAhead = waitingAhead;
      state.estimatedMinutes = estimatedMinutes;
    },
  },
});

export const { setQueue } = eventReservationSlice.actions;
export default eventReservationSlice.reducer;
