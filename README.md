# GNM Navigator

GNM Navigator — Android-ориентированная офлайн-образовательная платформа для последовательного изучения истории, терминологии и утверждений концепции Германской новой медицины (ГНМ), с обязательным критическим сопоставлением с современной научной и медицинской литературой.

## Product boundaries

- Приложение является образовательным справочником, а не медицинским сервисом.
- ГНМ не представляется как научно подтверждённая система диагностики или лечения.
- Утверждения концепции отделяются от современных медицинских знаний.
- Медицинские утверждения сопровождаются источниками и редакционной оценкой доказательности.
- Приложение не ставит диагнозы, не назначает лечение и не рекомендует отказываться от медицинской помощи.
- Первая версия ориентирована на Android и локальную работу без обязательной регистрации.

## Technology

Flutter / Dart, Material 3, Riverpod, go_router, Drift / SQLite, JSON and Markdown learning content, GitHub Actions.

## Development

The pinned toolchain is managed by mise.

    mise install
    mise run setup
    mise run format
    mise run analyze
    mise run test
    mise run check
    mise run build:apk

Pull requests target develop. The main branch remains release-only.

## Documentation

See docs/vision.md, docs/architecture.md, docs/domain-model.md, docs/data-model.md, docs/tech-stack.md, docs/content-policy.md, and docs/roadmap.md.

## Medical and editorial safety

Content describing GNM is presented as a description of a historical/alternative conceptual system, not as established biological fact. Each health-related claim must be assessed separately, dated, and linked to reliable sources. Material involving cancer, infections, autism, eating disorders, self-harm, or acute symptoms requires additional editorial and safety review.
