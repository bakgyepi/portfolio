import { useSelector, useDispatch } from 'react-redux'
import { selectLineupWithStatus, toggleReminder } from '../store/slices/lineupSlice'
import { NavLink } from 'react-router-dom'

export default function Home() {

    const lineup = useSelector(selectLineupWithStatus)
    const dispatch = useDispatch()

    return (
        <>
        <div className="inner">
            <div className="home-title">
                <div className="home-title__desc">
                    <div className="title">
                        FIELD NOISE '26
                    </div>
                    <span>
                        ● LIVE
                    </span>
                </div>
                <div className="home-title__main">
                    <div className="left">
                        <span>ADMIT ONE / DAY 1</span>
                        <h1>6.28 SAT</h1>
                        <p>들녘 공원 · 11:00-22:00</p>
                    </div>
                    <div className="right">
                        <span>GATE</span>
                        <h2>B</h2>
                    </div>
                </div>
            </div>
            <div className="home-info">
                <ul>
                    <li>
                        <p>SHUTTLE</p>
                        <h2>16:40</h2>
                        <span>잠실역 → 행사장</span>
                    </li>
                    <li>
                        <p>EVENT QUEUE</p>
                        <h2>#23</h2>
                        <span>앞 5팀 · 12분</span>
                    </li>
                    <li>
                        <p>ORDER #A28</p>
                        <h2>7 MIN</h2>
                        <span>버거트럭 · 조리중</span>
                    </li>
                    <li>
                        <p>알림</p>
                        <h2>3</h2>
                        <span>예정된 공연</span>
                    </li>
                </ul>
            </div>
            <div className="home-red">
                <div className="home-red__title">
                    긴급
                </div>
                <div className="home-red__desc">
                    우천; 우비 배부 중. 메인 17:00 
                    <strong> 30분 지연</strong>
                </div>
            </div>
            <div className="home-tt">
                <div className="home-tt__title">
                    <h2>
                        TIMETABLE
                    </h2>
                    <div className="tab">
                        <a href="" className="on">MAIN</a>
                        <a href="">FOREST</a>
                    </div>
                </div>
                <div className="home-tt__list">
                    <ul>
                        {lineup.map((p) => (
                        <li className={p.status}>
                            <div className="title">
                                <span>{p.startTime}</span>
                                <div className='artist'>{p.artist}
                                    {p.headline && <span className='headline'>HEADLINE</span>}
                                </div>
                            </div>
                            <div className='info'>
                            {/* {p.status} */}
                            {p.status === 'upcoming' && (
                                <button
                                type="button"
                                onClick={() => dispatch(toggleReminder(p.id))}
                                className={p.reminderOn ? 'active' : ''}
                                aria-pressed={p.reminderOn}
                                >
                                알림 {p.reminderOn ? 'ON' : 'OFF'}
                                </button>
                            )}
                            {p.status === 'now' && <span></span>}
                            {p.status === 'ended' && <span>종료</span>}
                            </div>
                        </li>
                        ))}
                    
                    </ul>
                </div>
            </div>
        </div>
        <footer>
            <nav>
                <ul>
                    <li className='active'><a href="#" ><span className="rec"></span>HOME</a></li>
                    <li><a href="#"><span className="dia"></span>MAP</a></li>
                    <li><a href="#"><span className="cir"></span>ORDER</a></li>
                    <li><a href="#"><span className="rad"></span>TALK</a></li>
                    <li><a href="#"><small>+</small>INFO</a></li>
                </ul>
            </nav>
        </footer>
        </>
        
    )

}