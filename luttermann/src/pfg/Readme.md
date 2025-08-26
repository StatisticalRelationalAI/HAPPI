Parameterized Factor Graph = Lifted Representation of FG
-> lifted inference decreases inference time and enables a compacter representation

Logical Variable (LogVar): variable for an instance from a domain, e.g. "X can be Alice or Bob" domain(X) = {Alice, Bob}
-> domain is a vector of possible values
Parameterized Random Variable (PRV): combines logvars with random variables (is a SET of RV!!), e.g. "Salery(E), E is a logvar with domain(E)={Alice, Bob}"
Parameterized Factor (ParFactor): lifted factor: , e.g. "phi(Salery(e), Gender(e)) | [constraint]"
Constraint: a set of Valid assignments to the logvars
-> a factor maps the value of random variables (its arguments) to a potential
-> the whole factor graph represent the joint probability of an assignment of the random variables
    -> all factors (with a subset of the assignment regarding to their arguments) multiplied lead to the JOINT POTENTIALS
    -> normalized joint potentials (with Z, the partition function) = joint probability distribution

ground(PFG) corresponding factor graph (not implemented for Counted RV, real constraints (this is backed by assertions in the function))

Queries: marginal probability of randvar 