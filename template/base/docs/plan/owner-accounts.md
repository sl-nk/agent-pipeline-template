# Accounts and actions only the owner can do

Creating accounts, paying, accepting terms, handing over tokens. The code works without them (`fake` adapter or optional
variable); each row switches something real on.

**How to hand over a token:** set it yourself with `gh secret set NAME --env staging` (it asks for the value), or keep it in
a file outside the repository and tell the agent the path. Never paste it into a document or an issue.

| # | Account / action | Free? | Unlocks | Hand over (name of secret or variable) | Needed in | Status |
|---|---|---|---|---|---|---|
