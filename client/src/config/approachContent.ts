export const approachDefaults = {
  "approach_title": "Comment sont composés nos packs ?",
  "approach_intro": "Chez Hormone & Harmonie, nos packs reposent sur 3 piliers de la naturopathie : la phytothérapie, la gemmothérapie et la nutrithérapie.",
  "approach_description": "Parce que deux personnes ayant la même problématique n'ont pas forcément les mêmes besoins, nous sélectionnons et associons ces différentes approches en tenant compte du profil, des besoins, des symptômes dominants et du projet de grossesse lorsqu'il existe.",
  "approach_phyto_title": "1. Phytothérapie",
  "approach_phyto_text": "Nous utilisons les bienfaits des plantes, notamment à travers nos tisanes, sélectionnées et formulées selon des besoins spécifiques.",
  "approach_gemmo_title": "2. Gemmothérapie",
  "approach_gemmo_text": "Elle utilise des macérats issus de bourgeons et de jeunes pousses. Ils sont sélectionnés pour compléter l'accompagnement selon les besoins de chaque profil.",
  "approach_nutri_title": "3. Nutrithérapie",
  "approach_nutri_text": "Elle repose sur une sélection ciblée de vitamines, minéraux, acides gras et antioxydants afin de compléter les apports nutritionnels et soutenir le fonctionnement normal de l'organisme.",
  "approach_note": "Notre objectif : associer ces trois piliers de façon cohérente afin de proposer un accompagnement global et adapté à chaque profil."
};
export type ApproachKey = keyof typeof approachDefaults;
export const approachLabels: Record<ApproachKey, string> = {
  "approach_title": "Titre de la section",
  "approach_intro": "Paragraphe d’introduction",
  "approach_description": "Paragraphe complémentaire",
  "approach_phyto_title": "Bloc 1 — Titre",
  "approach_phyto_text": "Bloc 1 — Texte",
  "approach_gemmo_title": "Bloc 2 — Titre",
  "approach_gemmo_text": "Bloc 2 — Texte",
  "approach_nutri_title": "Bloc 3 — Titre",
  "approach_nutri_text": "Bloc 3 — Texte",
  "approach_note": "Texte sous les trois blocs"
};
export const approachKeys = Object.keys(approachDefaults) as ApproachKey[];
