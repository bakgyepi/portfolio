export default function About({ onBack }) {
  return (
    <div className="page">
      <p className="page-eyebrow">About</p>
      <h2 className="page-title">이 서비스에 대하여</h2>

      <section className="about-section">
        <h3>붓다톡은</h3>
        <p>
          마음속 고민을 털어놓으면, 초기 불교 경전에서 관련된 가르침을 찾아
          부처님의 말투로 답해 주는 대화 서비스입니다.
        </p>
      </section>

      <section className="about-section">
        <h3>답변은 이렇게 만들어져요</h3>
        <ol>
          <li>질문이 불교·삶의 고민과 관련된 주제인지 먼저 살핍니다.</li>
          <li>경전 데이터베이스에서 질문과 가까운 구절을 찾습니다.</li>
          <li>찾은 구절이 질문과 정말 관련 있는지 다시 확인합니다.</li>
          <li>그 구절을 근거로 답변을 만들고, 경전에 없는 내용을 지어내지 않았는지 점검합니다.</li>
        </ol>
      </section>

      <section className="about-section">
        <h3>경전 출처</h3>
        <p>
          빠알리 니까야(디가·맛지마·상윳따·앙굿따라·쿳다까 니까야)의
          Bhikkhu Sujato 영어 번역을 사용합니다. 원문은{' '}
          <a href="https://suttacentral.net" target="_blank" rel="noreferrer">SuttaCentral</a>
          에서 퍼블릭 도메인(CC0)으로 공개되어 있습니다.
        </p>
      </section>

      <section className="about-section">
        <h3>알아 두세요</h3>
        <p>
          붓다톡은 AI가 만든 답변으로, 실제 스님이나 상담 전문가의 조언을 대신하지 않습니다.
          답변이 경전의 뜻과 다를 수 있으니, 출처에 표시된 경전을 직접 읽어 보시길 권합니다.
          마음이 많이 힘드시다면 가까운 사람이나 전문 상담 기관에 도움을 청해 주세요.
        </p>
      </section>

      <div className="page-actions">
        <button className="page-btn" onClick={onBack}>대화로 돌아가기</button>
      </div>
    </div>
  );
}
