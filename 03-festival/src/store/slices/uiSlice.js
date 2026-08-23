import { createSlice } from '@reduxjs/toolkit';

const initialState = {
  activeTab: 'HOME', // 'HOME' | 'MAP' | 'ORDER' | 'TALK' | 'INFO'
  modals: {
    foodTruckDetail: false,
  },
};

const uiSlice = createSlice({
  name: 'ui',
  initialState,
  reducers: {
    setActiveTab(state, action) {
      state.activeTab = action.payload;
    },
    openModal(state, action) {
      state.modals[action.payload] = true;
    },
    closeModal(state, action) {
      state.modals[action.payload] = false;
    },
  },
});

export const { setActiveTab, openModal, closeModal } = uiSlice.actions;
export default uiSlice.reducer;
