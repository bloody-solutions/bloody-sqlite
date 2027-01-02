# Bloody SQLite

## C1 · System context

```mermaid
flowchart TD
  D["Developer"] -->|runs SQL| S["Bloody SQLite"]
  A["Bloody SQLite Browser"] -->|embeds library| S
  S -->|exports CSV or TSV| T["Data tools"]
  S -->|reads or writes| F[("Local SQLite file")]
```

## C2 · Containers

```mermaid
flowchart TD
  C["CLI with bloody_db and bsqlite"] -->|reads or writes| F[("SQLite file")]
  C -->|runs temporary queries| R[("Private memory")]
  H["Blood app with bloody_db and bsqlite"] -->|opens database| F
  H -->|creates temporary database| M[("App memory")]
```
