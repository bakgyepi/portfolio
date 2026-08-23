import { createSlice } from '@reduxjs/toolkit';

const initialState = {
  activeTab: 'chat', // 'chat' | 'lostFound'
  rooms: [
    {
      id: 'r1',
      name: '현장 전체 안내방',
      lastMessage: '메인스테이지 라이브 지금 다시 보러 오세요…',
      lastMessageAgo: '방금',
      unreadCount: 128,
    },
    {
      id: 'r2',
      name: '동대리 구역 모임',
      lastMessage: 'B구역 같이 노는 사람 분 구해요~',
      lastMessageAgo: '2분',
      unreadCount: 42,
    },
    {
      id: 'r3',
      name: '푸드존 맛집 추천방',
      lastMessage: '줄 짧은 추천 트럭 알려주세요…',
      lastMessageAgo: '5분',
      unreadCount: 0,
    },
  ],
  activeRoomId: null,
  messagesByRoom: {},
};

const chatSlice = createSlice({
  name: 'chat',
  initialState,
  reducers: {
    setActiveTab(state, action) {
      state.activeTab = action.payload;
    },
    openRoom(state, action) {
      state.activeRoomId = action.payload;
    },
    sendMessage(state, action) {
      const { roomId, text, sender } = action.payload;
      if (!state.messagesByRoom[roomId]) state.messagesByRoom[roomId] = [];
      state.messagesByRoom[roomId].push({ id: `${Date.now()}`, text, sender });
    },
  },
});

export const { setActiveTab, openRoom, sendMessage } = chatSlice.actions;
export default chatSlice.reducer;
