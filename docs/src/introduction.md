# Introduction to probabilistic inference
- **Random Variables** are used to model the probability of events. E.g. ``Epid`` models the probability of an epidemic. The **range** of this random variable can either be ``[true, false]``.
- In a modeling context there are several RV: e.g. also ``Nat.Flood`` (probability of a natural flooding)
- A **world** is a specific assignment of these RV´s
- **factors** model the relationship between the RV´s. A factor is a function that returns a **potential** to a given ** assigmenent.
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

## Queries
- This representation can be used for **querying**:
    - marginal distribution e.g. ``\mathbb{P}[X_1]``
    - conditional distribution e.g. ``\mathbb{P}[X_1|X_2]``
    - Most probable assignment e.g. 
- Problem: With just a bit bigger graphs the computation of these queries gets very difficult
- Solution: Use a **lifted representation** where the random variables are parameterized with logical variables

- example2
```@raw html
<iframe src="assets/figure.html" style="height:500px;width:100%;"></iframe>
```

## Data to FG / PFG
- add here

# Parameterized Factor Graph
- Lifted Representation of FG (exploiting symetries to get compacter form): lift variables and factors to a more abstract representation
- lifted inference decreases inference time and enables a compacter representation
- test ``\sqrt[n]{1 + x + x^2 + \ldots}``

## Context
- symetries / indistinguishabilities in a factor graph => factors share information
- factors are symetric <=> factors have identical potential table
---
- **Color Passing (CP) / CompressFactorGraph Algorithm**: find symetries in an FG based on the potentials of the factors
    - does not consider all symetries, eg. when facator is commutative
    - commutative: order of arguments does not matter
    - [link paper Counting Belief Propagation](https://alchemy.cs.washington.edu/papers/pdfs/kersting-al09.pdf)
- **Luttermann2023 Advanced CP (ACP)**: Also exploit symetries in commutative factors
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

## Explanations
- **Logical Variable (LogVar)**: variable for an instance from a domain, e.g. "X can be Alice or Bob" domain(X) = {Alice, Bob}
    - domain is a vector of possible values
- **Constraint**: a set of Valid assignments to the logvars
- **Counting Random Variable (CRV)**: when the arguments order does not matter: represent the possible assignment to undistiguishable random variables by a set of histograms. (assignment = the value of occurence of each element in the union of domains)
    - maps histograms to potentials
- **Parameterized Random Variable (PRV)**: liftet random variable: combines logvars with random variables (is a SET of RV!!), e.g. "Salery(E), E is a logvar with domain(E)={Alice, Bob}"
Parameterized Factor (ParFactor): lifted factor: , e.g. "phi(Salery(e), Gender(e)) | [constraint]"
    - a **factor** maps the value of random variables (its arguments) to a potential
- the whole factor graph represent the joint probability of an assignment of the random variables
    - all factors (with a subset of the assignment regarding to their arguments) multiplied lead to the JOINT POTENTIALS
    - normalized joint potentials (with Z, the partition function) = joint probability distribution
- **ground(PFG)** corresponding factor graph (not implemented for Counted RV, real constraints (this is backed by assertions in the function))


- Lifted Junction Tree Algorithm (LJT) (Inference Algorithm)

- Je nachdem in welcher Reihenfolge man bestimmte Faktoren zusammenfasst ändert sich der PFG
    - Faktoren zusammenfassen wenn identisch nur anders skaliert

    - Faktoren zusammenfassen die sich nur um ein eps unterscheiden (skalierung eps ?)
    - Symmetrische Faktoren zusammenfassen (symetries)

    - Permutierte Faktoren zusammenfassen (commutative)

-> ACP fasst permutierte faktoren und symetrische faktoren zusammen (Permutationen erkannt durch Histogramme von CRV)