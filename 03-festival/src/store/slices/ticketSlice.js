import { createSlice } from '@reduxjs/toolkit';

const initialState = {
  ticketType: 'ADMIT ONE',
  day: 1, // 1일권 데모라 DAY 1로 고정
  gate: 'B',
  admitted: false,
  qrValue: 'FN26-DEMO-TICKET',
};

const ticketSlice = createSlice({
  name: 'ticket',
  initialState,
  reducers: {
    admit(state) {
      state.admitted = true;
    },
  },
});

export const { admit } = ticketSlice.actions;
export default ticketSlice.reducer;
