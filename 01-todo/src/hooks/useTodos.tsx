import { useState } from 'react';
import { getLocalDateString} from '../utils/date';
import type { RoutineItem, Todo } from '../types/todo';

// 기본 루틴이 한 번 추가됐는지 기록 (사용자가 지워도 다시 생기지 않도록)
const DEFAULT_ROUTINE_SEEDED_KEY = 'todo-default-routine-seeded';

// 기본 매일 루틴: 물 마시기 (종료일 없음 = 계속 반복)
function createDefaultRoutine(): RoutineItem {
    const today = getLocalDateString();
    return {
        id: 0,
        type: 'routine',
        emoji: '💧',
        text: '물 마시기',
        startDate: `${today.substring(0, 7)}-01`,
        endDate: '',
        completedDates: [],
        alarmTime: null,
    };
}

const MOCK_TODOS: Todo[] = [
    {
        id: 1,
        type: 'todo',
        emoji: '🏃',
        text: '아침 러닝',
        date: getLocalDateString(),
        completed: false,
    }
];

function loadTodos(): Todo[] {
    const savedNewList = localStorage.getItem('todo-routine-list');
    if (savedNewList) {
        return JSON.parse(savedNewList) as Todo[];
    }

    const savedOldList = localStorage.getItem('todo-list');
    if (savedOldList) {
        const parsed = JSON.parse(savedOldList) as Array<Partial<Todo> & { id: number; text?: string; completed?: boolean }>;
        const todayStr = getLocalDateString();
        return parsed.map(t => ({
            id: t.id,
            type: 'todo',
            emoji: t.emoji || '📝',
            text: t.text || '',
            date: todayStr,
            completed: Boolean(t.completed)
        }));
    }
    return MOCK_TODOS;
}

export function useTodos() {
    const [todos, setTodos] = useState<Todo[]>(() => {
        const list = loadTodos();

        // 기본 루틴은 최초 1회만 추가
        if (localStorage.getItem(DEFAULT_ROUTINE_SEEDED_KEY)) return list;
        localStorage.setItem(DEFAULT_ROUTINE_SEEDED_KEY, '1');

        const hasWaterRoutine = list.some(t => t.type === 'routine' && t.text === '물 마시기');
        return hasWaterRoutine ? list : [createDefaultRoutine(), ...list];
    });
    return { todos, setTodos };
}
