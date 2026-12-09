# Methods Used In Workflow


## **Overview**  
```mermaid
flowchart TD; 
    A[Raw Reads]-->B[Trimming];
    B[Trimming]-->C[Alignment];
    C[Alignment]-->D[Formatting];
    D[Formatting]-->E[Variant Calling];
    E[Variant Calling]-->F[Annotation];
    E[Variant Calling]-->G[Fst Measurements];
```


## Methods, Software, and Parameters

### Data Procurement  
* NCBI SRA ....  
* Robert's lab sequencing experiments...  

*Description of software and sample selection choices and any inital QC*  

### Trimming 
* ```Trimmomatic```



### Alignment 
* ```BWA-mem```


### Formating
* ```samtools```
* ```picard```
* ```qualimap```



### Variant Calling 
* ```Free Bayes```  
* nf module implementation for parallel calls

*Describing the QC  measures*   

## Downstream Analysis

### Fst Calculations 
* ```VCFtools```  


### Annotation 
* ```Annovar```  

