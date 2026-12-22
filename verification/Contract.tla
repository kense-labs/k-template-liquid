---- MODULE Contract ----
\* sync: 6322cfc7d3e6e65349f800bd66babfd22fc69581
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@6322cfc
\* anchor accepted: verification/model.k:5@6322cfc
\* anchor post: verification/model.k:5@6322cfc
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {4,8,12,17}
Observed == {4,8,12,17}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@6322cfc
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
