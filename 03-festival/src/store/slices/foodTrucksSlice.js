import { createSlice } from '@reduxjs/toolkit';

const initialState = {
  trucks: [
    {
      id: 'truck-smokehouse',
      name: '버거트럭 / SMOKEHOUSE',
      category: '푸드존',
      waitCount: 7,
      avgWaitMin: 12,
      menu: [
        { id: 'm1', name: '스모크 치즈버거 세트 · 더블 패티', price: 12000 },
        { id: 'm2', name: '베이컨 BBQ버거 (한정 베이컨 추가)', price: 13500 },
        { id: 'm3', name: '트러플 감자칩 사이드', price: 6000 },
      ],
    },
    {
      id: 'truck-cheongchul',
      name: '청춘 렌카',
      category: '주점',
      waitCount: 3,
      avgWaitMin: 9,
      menu: [],
    },
    {
      id: 'truck-durrek',
      name: '들녘 야시장 맥주',
      category: '주점',
      waitCount: 0,
      avgWaitMin: 7,
      menu: [],
    },
  ],
};

const foodTrucksSlice = createSlice({
  name: 'foodTrucks',
  initialState,
  reducers: {
    setWaitCount(state, action) {
      const { truckId, waitCount } = action.payload;
      const truck = state.trucks.find((t) => t.id === truckId);
      if (truck) truck.waitCount = waitCount;
    },
  },
});

export const { setWaitCount } = foodTrucksSlice.actions;
export default foodTrucksSlice.reducer;
