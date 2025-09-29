# hACP

## build docs
```bash
cd hACP/docs
julia --project=.
]
add Documenter
dev ../
```

```bash
cd hACP/docs
julia --project=. make.jl
```

## add apckage
```bash
cd hACP
julia --project=.
]
add package_name
```

## execute file in julia project
```bash
cd hACP
julia --project=. src/hierarchical_ordering.jl
```