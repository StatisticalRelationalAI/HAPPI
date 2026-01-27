## Queries
- This representation can be used for **querying**:
    - marginal distribution e.g. ``\mathbb{P}[X_1]``
    - conditional distribution e.g. ``\mathbb{P}[X_1|X_2]``
    - Most probable assignment e.g. 
- **Problem:** Queries are very expensive to infere even on smal graphs
- **Solution:** Use a **lifted representation** where the random variables are parameterized with logical variables

## Summary
There are at least two main areas of interest:
1) Efficient Inference Algorithms on Lifted Representations
    - e.g. Lifted Junction Tree Algorithm (LJT)
2) **Construction of Lifted Representations**
    1) Learn a Network Structure from Data
    2) Learn potentials from Data
    3) Exploit Symmetries in the Graph to improve the lifted representation

## Explanations
- Je nachdem in welcher Reihenfolge man bestimmte Faktoren zusammenfasst ändert sich der PFG
    - Faktoren zusammenfassen wenn identisch nur anders skaliert

    - Faktoren zusammenfassen die sich nur um ein eps unterscheiden (skalierung eps ?)
    - Symmetrische Faktoren zusammenfassen (symetries)

    - Permutierte Faktoren zusammenfassen (commutative)

-> ACP fasst permutierte faktoren und symetrische faktoren zusammen (Permutationen erkannt durch Histogramme von CRV)