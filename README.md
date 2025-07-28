# Contingency-Analysis-in-IEHS

<div align="center">

![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg) 
![MATLAB](https://img.shields.io/badge/MATLAB-2022b+-red.svg)

</div>

### Abstract

Intensified coupling between **electricity and heating systems** increases the risk of cascading failure, necessitating the contingency analysis in **integrated electricity and heating systems (IEHS)**. <br>
However, current studies assume *steady hydraulics* and focus on the malfunctions caused by thermal fluctuations without justifying the simplification of hydraulics. Thus, this paper proposes a combined *hydraulic transients* and *thermal dynamics* modelling and simulation framework for IEHS contingencies, laying the basis for a more realistic electric-heating fault propagation analysis.

### Case

* 1 Case I (DHS-6nods + EPS-6buses)

<div align="center">
![Case I](Case_Fig/CaseI.png "Case I")
</div>

* 2 Case II (DHS-69nods + EPS-19buses)

<div align="center">
![Case II](Case_Fig/CaseII.png "Case II")
</div>

* 3 Case III (DHS-228nodes + EPS-118buses)

<div align="center">
![Case III](Case_Fig/CaseIII.png "Case III")
</div>

### Architecture
```
Code
├── LICENSE
├── .gitattributes
├── README.md
├── Case_Fig
│   ├── CaseI.png
│   ├── CaseII.png                      
│   └── CaseIII.png            
├── Case I   
│   ├── HTS
│   ├── IEHS+HSS                  
│   └── IEHS+HTS
├── Case II
│   ├── HSS
│   ├── HTS                  
│   └── IEHS+HTS
├── Case III 
│   ├── HSS
│   ├── IEHS+HSS                  
│   └── IEHS+HTS            
├── Case III 
│   ├── HSS
│   ├── IEHS+HSS                  
│   └── IEHS+HTS  
├── test-service.js
└── tools
```

