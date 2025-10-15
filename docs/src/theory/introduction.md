# Introduction to probabilistic inference
- **Random Variables** are used to model the probability of events. E.g. ``Epid`` models the probability of an epidemic. The **range** of this random variable can either be ``[true, false]``.
- In a modeling context there are several RV: e.g. also ``Nat.Flood`` (probability of a natural flooding)
- A **world** is a specific assignment of these RV´s
- **factors** model the relationship between the RV´s. A factor is a function that returns a **potential** to a given **assigmenent**.
- Potentials can be thought of as a compatibility score for an assignment: e.g. ``\phi(Epid = true, Nat.Flood = True)`` could be ``8``

## Factor Graphs
- Technically, a Factor Graph is a tuple ``(V,E)`` with the vertices ``V = R \cup \Phi`` where ``R = \{R_1, ..., R_n\}`` are the random variables and ``\Phi`` are the Factors. The edges ``E`` are thus ``E \subseteq R \times \Phi``
- A factor is a n-dimensional function (n = number of connected RVs). The values of this function  (**potentials**) are given by
```math
\phi_j(R_j): (\times_{R \in R_j} range(R)) \to \mathbb{R}_{>0}
```
- the joint potential is ``\Psi = \prod_{j=1}^m \phi_j(r_j)``
- to get probabilities the joint potential has to be normalized with ``Z = \sum_r \prod_{j=1}^m \phi_j(r_j)``:
```math
\mathbb{P}(R_1, ..., R_n) = \frac{1}{Z} \Psi
```

```@raw html
<iframe src="../assets/example_fg.html" style="height:275px;width:100%;"></iframe>
```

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