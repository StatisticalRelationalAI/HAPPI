# hACP

## prepare hACP project
```bash
cd hACP
julia --project=.
]
instantiate
```

## prepare docs project
```bash
cd hACP/docs
julia --project=.
]
dev ../
add Documenter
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