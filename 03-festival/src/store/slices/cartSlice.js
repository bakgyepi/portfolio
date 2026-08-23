import { createSlice } from '@reduxjs/toolkit';

const initialState = {
  items: [], // { menuItemId, truckId, name, price, qty }
  order: {
    id: 'A28',
    truckId: 'truck-smokehouse',
    status: 'preparing', // 'preparing' | 'ready' | 'picked_up'
    pickupNumber: 'A28',
    // 절대 시각 대신 "분 단위"로 저장 -> 매일 동일하게 재현됨
    estimatedMinutes: 7,
  },
};

const cartSlice = createSlice({
  name: 'cart',
  initialState,
  reducers: {
    addItem(state, action) {
      const item = action.payload;
      const existing = state.items.find((i) => i.menuItemId === item.menuItemId);
      if (existing) existing.qty += 1;
      else state.items.push({ ...item, qty: 1 });
    },
    removeItem(state, action) {
      state.items = state.items.filter((i) => i.menuItemId !== action.payload);
    },
    setOrderStatus(state, action) {
      state.order.status = action.payload;
    },
  },
});

export const { addItem, removeItem, setOrderStatus } = cartSlice.actions;
export default cartSlice.reducer;

export const selectCartTotal = (state) =>
  state.cart.items.reduce((sum, i) => sum + i.price * i.qty, 0);
export const selectCartCount = (state) =>
  state.cart.items.reduce((sum, i) => sum + i.qty, 0);
