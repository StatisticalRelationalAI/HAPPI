<table style="border:none;">
  <tr>
    <td style="border:none;">
      <h1>
        Human-aware PGMs and Probabilistic Inference via Lifted Model Reconciliation (HAPPI)
      </h1>
    </td>
    <td style="border:none;">
      <img src="docs/juliaACPHAPPI.png" width="500">
    </td>
  </tr>
</table>

More Information can be found [here](https://www.uni-muenster.de/Informatik.AGBraun/en/research/projects/happi.shtml)

# Acknowledgments
This work was partially funded by the Ministry of Culture and Science of the German State of North Rhine-Westphalia.

## Getting started

### prepare hACP project
```bash
cd hACP
julia --project=.
]
instantiate
```

### prepare docs project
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

### add package
```bash
cd hACP
julia --project=.
]
add package_name
```
