# Planejamento — harbinger

Somente o que vem a seguir. O pacote R `harbinger` (detecção de eventos em séries temporais do
ecossistema DAL) tem port Python público `pyharbinger`, que espelha seus detectores (ver
`../../pyharbinger/develop/mapeamento.md`). Os detectores concretos Deep ++ e seus exemplos
pertencem a `daltoolboxdp`/`pydaltoolboxdp` (ver `deep_ownership.md`); aqui ficam os contratos e
os detectores genéricos. Ao concluir um passo, registrar no histórico e atualizar este arquivo.

**Estado de partida:** `harbinger` **2.2.777** (em `origin/master`), com `UFCIRJ` como instituição.
Largou **9/9 pacotes externos de algoritmo** (PELT/BinSeg/AMOC e MODWT reescritos nativamente),
exemplos reestruturados e paridade R↔Python validada família a família junto do `pyharbinger`.

## Pendente

- **Uniformização da paridade** entre repositórios (alinhamento fino), conforme
  `../../pydaltoolbox/develop/parity-uniformizacao.md`, casado com o `pyharbinger`.
- **Submissão ao CRAN** (Eduardo faz): `harbinger 2.2.777`, incluindo a renderização do pipeline
  de docs (`examples/*.md` + `docs/`).

## Regras permanentes

- Bug em qualquer lado (R ou Python): localizar nos dois; pedir confirmação antes de corrigir.
- Documentação justa: teoria + `@references` / `References:` ao paper/autor original por detector;
  sem alfinetadas na doc — remoção de dependência vai na mensagem de commit.
- Releitura nativa / `++`: evitar dependência externa desnecessária com releitura a partir das
  equações publicadas (crédito ao artigo). Gate: port fiel = paridade exata do conjunto `idx`
  (0-based); método `++` = SoftED-F1 vs ground truth acima da referência.
- Mesma entrada/seed nos dois lados; paridade é concordância depois dos dois certos.
- Trabalhar em `master` (branch default deste repo), sem branches órfãs.
- `devtools::document()` regenera `NAMESPACE`/`man`; rodar R de arquivo `.R` via `Rscript --vanilla`.
- Instalação a partir do GitHub pelo padrão `pak` (`pak::pak("cefet-rj-dal/harbinger")`).
- Não publicar no CRAN, commitar ou fazer push sem autorização explícita do Eduardo.
