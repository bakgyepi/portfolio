import { createSlice } from '@reduxjs/toolkit';

const initialState = {
  posts: [
    {
      id: 'lf1',
      foundLocation: 'C구역 근처',
      itemDesc: '지갑, 신분증/카드 포함',
      status: 'unclaimed', // 'unclaimed' | 'claimed'
      foundAgo: '15분 전',
    },
  ],
};

const lostAndFoundSlice = createSlice({
  name: 'lostAndFound',
  initialState,
  reducers: {
    addPost(state, action) {
      state.posts.unshift({ ...action.payload, status: 'unclaimed' });
    },
    markClaimed(state, action) {
      const post = state.posts.find((p) => p.id === action.payload);
      if (post) post.status = 'claimed';
    },
  },
});

export const { addPost, markClaimed } = lostAndFoundSlice.actions;
export default lostAndFoundSlice.reducer;
