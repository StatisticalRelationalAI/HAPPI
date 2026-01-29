# hACP.jl package

This package offers algorithms to perform Color Passing, used to obtain Lifted Representations of Factor Graphs. This offers a compacter representation and decreased inference time. Currently, only discrete Random Variables are supported. In the following Chapter **Overview** is given first an tehoretical introduction. Then a compact API Overview is given.

# Literature / References
- symetries / indistinguishabilities in a factor graph => factors share information
- factors are symetric <=> factors have identical potential table
---
- **Color Passing (CP) / CompressFactorGraph Algorithm**: find symetries in an FG based on the potentials of the factors
    - does not consider all symetries, eg. when facator is commutative
    - commutative: order of arguments does not matter
    - [link paper Counting Belief Propagation](https://alchemy.cs.washington.edu/papers/pdfs/kersting-al09.pdf)
- **Luttermann2023 Advanced CP (ACP)**: Also exploit symetries in commutative factors
    - [link paper Colour Passing Revisited](https://arxiv.org/pdf/2309.11236)
    - introduced logvars to be independent of inference algorithms
    - uses CRVs to identify indistinguishable factors **independently** of the order of their arguments
    - symetries **within the factor** (lift random variables)
        - if there a subset of random variables S, under which the factor is commutative introduce a CVR for these randvars:
![show partial commutative factor](./assets/commutative.png)
    - symetries **between factors** (lift factors)
        - necessary and sufficient condition to check the equivalence of the potential-tables of a factor
- **Luttermann2024a**: eps-equivalence of factors instead of strict equivalence: in real world indistiguishable objects are slightly different in data. Pregroup Factors based on eps-equivalence -> ACP -> update potentials to mean of groups to minimize error
- **Speller**: build Hierarchy of models (by building a hierarchy for eps that is "group preserving for higher eps").
    - also hierarchy on error bounds -> allows to balance between accuracy and compression
    - eps-equivalence with a distance meassure that is equivalent to lutterman et al. but allows eps-hierarchiy ?