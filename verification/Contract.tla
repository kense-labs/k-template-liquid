---- MODULE Contract ----
\* sync: 7b8a4dea3ae6542479d8e686d96edd5e897fe1e1
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@7b8a4de
\* anchor accepted: verification/model.k:5@7b8a4de
\* anchor post: verification/model.k:5@7b8a4de
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {4,8,12}
Observed == {4,8,12}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@7b8a4de
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
