import { configureStore } from '@reduxjs/toolkit';

import festivalReducer from './slices/festivalSlice';
import ticketReducer from './slices/ticketSlice';
import lineupReducer from './slices/lineupSlice';
import mapReducer from './slices/mapSlice';
import foodTrucksReducer from './slices/foodTrucksSlice';
import cartReducer from './slices/cartSlice';
import shuttleReducer from './slices/shuttleSlice';
import eventReservationReducer from './slices/eventReservationSlice';
import notificationsReducer from './slices/notificationsSlice';
import chatReducer from './slices/chatSlice';
import lostAndFoundReducer from './slices/lostAndFoundSlice';
import uiReducer from './slices/uiSlice';

export const store = configureStore({
  reducer: {
    festival: festivalReducer,
    ticket: ticketReducer,
    lineup: lineupReducer,
    map: mapReducer,
    foodTrucks: foodTrucksReducer,
    cart: cartReducer,
    shuttle: shuttleReducer,
    eventReservation: eventReservationReducer,
    notifications: notificationsReducer,
    chat: chatReducer,
    lostAndFound: lostAndFoundReducer,
    ui: uiReducer,
  },
});

// RTK 미사용 시 아래처럼 타입 없이 사용
// import { useSelector, useDispatch } from 'react-redux';
