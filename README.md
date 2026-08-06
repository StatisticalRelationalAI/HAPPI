<table style="border:none;">
  <tr>
    <td style="border:none;">
      <h1 style="border:none;">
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

### Prepare the main Project
```bash
cd HAPPI
julia --project=.
]
instantiate
```

### Prepare and Run the Tests
```bash
cd HAPPI/test
julia --project=.
]
dev ../
instantiate
```
```bash
cd HAPPI/test
julia --project=. runtests.jl
```

### Add as Package
```bash
cd HAPPI
julia --project=.
]
add package_name
```
### Prepare and Build the Documentation
- Notice: because of API changes the Documentation does not build currently. This will be updated soon.
```bash
cd HAPPI/docs
julia --project=.
]
dev ../
add Documenter
```
```bash
cd HAPPI/docs
julia --project=. make.jl
```
