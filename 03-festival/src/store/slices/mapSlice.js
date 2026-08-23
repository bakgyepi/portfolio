import { createSlice } from '@reduxjs/toolkit';

const initialState = {
  userLocation: { x: 55, y: 65 }, // 데모용 mock 좌표 ("YOU ARE HERE")
  activeFilters: ['stage', 'food', 'wc', 'medical'],
  selectedPinId: 'truck-smokehouse',
};

const mapSlice = createSlice({
  name: 'map',
  initialState,
  reducers: {
    selectPin(state, action) {
      state.selectedPinId = action.payload;
    },
    toggleFilter(state, action) {
      const f = action.payload;
      state.activeFilters = state.activeFilters.includes(f)
        ? state.activeFilters.filter((x) => x !== f)
        : [...state.activeFilters, f];
    },
  },
});

export const { selectPin, toggleFilter } = mapSlice.actions;
export default mapSlice.reducer;
