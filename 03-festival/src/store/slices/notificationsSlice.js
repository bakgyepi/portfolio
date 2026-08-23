import { createSlice } from '@reduxjs/toolkit';

const initialState = {
  items: [
    { id: 'n1', type: 'order', message: '주문 #A28 준비 완료', read: false },
    { id: 'n2', type: 'lineup', message: '실리카겔 공연 20분 전', read: false },
    { id: 'n3', type: 'shuttle', message: '셔틀버스 탑승 10분 전', read: true },
  ],
};

const notificationsSlice = createSlice({
  name: 'notifications',
  initialState,
  reducers: {
    markAsRead(state, action) {
      const n = state.items.find((i) => i.id === action.payload);
      if (n) n.read = true;
    },
    addNotification(state, action) {
      state.items.unshift({ ...action.payload, read: false });
    },
  },
});

export const { markAsRead, addNotification } = notificationsSlice.actions;
export default notificationsSlice.reducer;

export const selectUnreadCount = (state) =>
  state.notifications.items.filter((n) => !n.read).length;
