```mermaid
flowchart LR
  skill1["ios-tuist-alpha"]
  skill2["ios-tuist-beta"]
  skill3["ios-tuist-gamma"]
  ref2["references/copy-only.md"]
  ref3["references/link-only.md"]
  ref4["references/shared.md"]
  template1["templates/minimal/"]
  subgraph all_skills["All skills include"]
    ref1["references/all.md"]
    script1["scripts/skill/collect.sh"]
  end
  skill1 -->|copy| ref2
  skill1 -->|link| ref3
  skill1 -->|linked copy| ref4
  skill1 -->|copy| template1
  skill2 -->|linked copy| ref4
  skill1 -. handoff .-> skill2
```
