import { Heart, Leaf, Pill, Sprout } from "lucide-react";
import { useSiteParams } from "../contexts/SiteParamsContext";
import { approachDefaults, type ApproachKey } from "../config/approachContent";
import { theme } from "../config/theme";

const pillars = [
  {
    icon: Leaf,
    title: "approach_phyto_title" as ApproachKey,
    text: "approach_phyto_text" as ApproachKey,
  },
  {
    icon: Sprout,
    title: "approach_gemmo_title" as ApproachKey,
    text: "approach_gemmo_text" as ApproachKey,
  },
  {
    icon: Pill,
    title: "approach_nutri_title" as ApproachKey,
    text: "approach_nutri_text" as ApproachKey,
  },
];

export function ApproachPage() {
  const { parameters } = useSiteParams();
  const content = (key: ApproachKey) => parameters?.[key] ?? approachDefaults[key];
  return (
    <div>
      {/* <section className="hh-approach-hero">
        <div>
          <h1>Notre approche</h1>
          <p className="script">Comment sont composés nos packs ?</p>
          <p>
            Chez Hormone & Harmonie, les packs reposent sur trois piliers de la naturopathie.
            La sélection dépend du profil, des symptômes dominants, du terrain, du projet de
            grossesse lorsqu'il existe et des besoins nutritionnels.
          </p>
        </div>
        <img src={approachImage} alt="Approche naturelle Hormone & Harmonie" />
      </section> */}

      <section className="hh-section">
        <div className="hh-section-heading">
          <h2>{content("approach_title")}</h2>
          <p className="whitespace-pre-line">{content("approach_intro")}</p>
          <p className="whitespace-pre-line">{content("approach_description")}</p>
        </div>
        <div className="hh-pillar-grid">
          {pillars.map((pillar, index) => (
            <article key={pillar.title} className={`hh-botanical-card hh-botanical-${index}`}>
              <svg className="hh-botanical-branch" viewBox="0 0 120 260" aria-hidden="true"><path d="M15 270 Q85 150 65 8" /><path d="M52 190 Q5 173 14 144 Q40 142 52 190 M62 156 Q110 133 102 106 Q75 116 62 156 M66 114 Q27 90 35 65 Q59 78 66 114 M67 72 Q91 49 79 20 Q62 36 67 72 M38 226 Q87 211 97 178 Q64 177 38 226" /></svg>
              <span className="hh-pillar-icon"><pillar.icon size={32} /></span>
              <h3>{content(pillar.title)}</h3>
              <div className="hh-pillar-ornament" aria-hidden="true">✿</div>
              <p className="whitespace-pre-line">{content(pillar.text)}</p>
              <span className="hh-botanical-accent" aria-hidden="true">{index === 0 ? "✺" : index === 1 ? "❧" : "◒"}</span>
            </article>
          ))}
        </div>
        <div className="hh-soft-note">
          <Heart size={24} />
          <span className="whitespace-pre-line">{content("approach_note")}</span>
        </div>
      </section>

      <style>{`
        .hh-approach-hero {
          align-items: center;
          background: ${theme.colors.background.primary};
          display: grid;
          gap: 2rem;
          grid-template-columns: minmax(0, 0.95fr) minmax(320px, 1.05fr);
          min-height: 560px;
          padding: 4rem max(1.25rem, 8vw);
        }
        .hh-approach-hero h1 {
          color: ${theme.colors.primary.main};
          font-family: ${theme.typography.fontFamily.primary};
          font-size: clamp(2.8rem, 6vw, 5.2rem);
          line-height: 1;
          margin: 0 0 0.5rem;
        }
        .hh-approach-hero .script {
          color: ${theme.colors.accent.dark};
          font-family: Georgia, serif;
          font-size: clamp(1.4rem, 3vw, 2rem);
          font-style: italic;
          margin: 0 0 1.5rem;
        }
        .hh-approach-hero p:not(.script) {
          color: ${theme.colors.text.primary};
          font-size: 1.08rem;
          line-height: 1.8;
          max-width: 640px;
        }
        .hh-approach-hero img {
          border-radius: 8px;
          box-shadow: ${theme.shadow.lg};
          height: min(440px, 56vw);
          object-fit: cover;
          object-position: right center;
          width: 100%;
        }
        .hh-section {
          background: ${theme.colors.background.secondary};
          padding: 4rem max(1.25rem, 8vw);
        }
        .hh-section-heading {
          margin: 0 auto 2rem;
          max-width: 820px;
          text-align: center;
        }
        .hh-section-heading h2 {
          color: ${theme.colors.accent.dark};
          font-family: ${theme.typography.fontFamily.primary};
          font-size: clamp(2rem, 4vw, 3rem);
          margin: 0 0 0.75rem;
        }
        .hh-section-heading p,
        .hh-pillar-grid p,
        .hh-soft-note {
          color: ${theme.colors.text.secondary};
          line-height: 1.7;
        }
        .hh-pillar-grid {
          display: grid;
          gap: 1.4rem;
          grid-template-columns: repeat(3, minmax(0, 1fr));
          margin: 0 auto;
          max-width: 1180px;
        }
        .hh-pillar-grid article {
          background: #fff;
          border: 1px solid ${theme.colors.border.light};
          border-radius: 8px;
          min-height: 250px;
          padding: 2rem;
          text-align: center;
        }
        .hh-pillar-grid svg {
          color: ${theme.colors.accent.main};
          margin-bottom: 1rem;
        }
        .hh-pillar-grid h3 {
          color: ${theme.colors.primary.main};
          font-size: 1.2rem;
          margin: 0 0 0.75rem;
        }
        .hh-soft-note {
          align-items: center;
          background: ${theme.colors.background.tertiary};
          border-radius: 8px;
          display: flex;
          gap: 0.9rem;
          margin: 1.5rem auto 0;
          max-width: 760px;
          padding: 1rem 1.2rem;
        }
        .hh-soft-note svg {
          color: ${theme.colors.primary.main};
          flex: 0 0 auto;
        }
        @media (max-width: 860px) {
          .hh-approach-hero,
          .hh-pillar-grid {
            grid-template-columns: 1fr;
          }
          .hh-approach-hero img {
            height: 320px;
          }
        }
      `}</style>
    </div>
  );
}

