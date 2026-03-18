#!/bin/bash

for f in .opencode/agents/gsd-*.md; do
  sed -i 's/^model: inherit$/model: amazeeai\/kimi-k2.5/' "$f"
done

# Fix the set-profile command
sed -i 's/^model: haiku$/model: amazeeai\/kimi-k2.5/' .opencode/command/gsd-set-profile.md
