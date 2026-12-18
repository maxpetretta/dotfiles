# PR diagrams

Clean beats complete. GitHub themes Mermaid to the reader's light or dark mode, so set no theme, colors, or `classDef`.

- Who calls whom (most behavior and architecture changes): `sequenceDiagram`. Shade the new or changed messages with one translucent `rect`, which reads in both modes:

      ```mermaid
      sequenceDiagram
        participant App
        participant Sync as SyncClient
        participant Cache
        App->>Sync: save(note)
        rect rgba(46, 164, 78, 0.15)
          Sync->>Cache: write(note)
          Cache-->>Sync: ok
        end
        Sync-->>App: saved
      ```

- Structure or dependencies: `flowchart TD`, never a wide `LR` chain, which runs under GitHub's pan and zoom buttons. Mark what's new in its label, such as `Cache["Cache (new)"]`.
- At most five participants or nodes and about five messages. Plain verb-phrase labels, no decision diamonds. Leave removed parts out of the diagram and name them in the text.
