# Parfactor Graph to BLOG
- see [Syntax Reference](https://people.csail.mit.edu/milch/blog/syntax.pdf)
- all non empty logvars are added as `type logvarname;` with its doamin values (eg. d1 and d2) seperated by comma `guaranteed logvarname d1,d2;`
- PRVs are added by `random Boolean prvname (logvar1, logvar2)` or `random Boolean prvname` given no logvars
- parfactors `parfactor `
- range_to_type only supports Boolean !