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

## FreeBayes Nextflow Parallelization

The `freebayes-nf` workflow accelerates variant calling by dividing the
reference genome into genomic windows (5 Mb by default) and running
independent FreeBayes processes in parallel. This improves performance
even for a single large BAM file, as parallelization occurs across
genomic regions rather than samples. The indexed BAM is accessed
directly without physically splitting the file.

### Computational Resources

Each Swan compute node has 56 CPU cores and 256 GB of RAM. FreeBayes is
primarily single-threaded, and the number of concurrent processes is
limited by the memory requested per task.

| Memory per task | Concurrent tasks | Ideal speedup |
|-----------------|------------------|---------------|
| 16 GB (default) | 15               | 15x           |
| 8 GB            | 31               | 31x           |
| 4 GB            | 56               | 56x           |

Estimates reserve 8 GB for Nextflow and system overhead.

### Performance Considerations

- Smaller genomic windows improve load balancing but increase task
  scheduling and I/O overhead.
- Sequencing depth and regional complexity influence memory consumption
  and execution time.
- Concurrent access to the same BAM file may create filesystem I/O
  bottlenecks.
- Actual speedup will be lower than theoretical estimates due to
  computational overhead and final VCF merging.

### Optimization Strategy

Initially, retain the default 5 Mb window size and 16 GB memory
allocation per FreeBayes task. Evaluate actual CPU utilization,
peak memory consumption, and execution time using the Nextflow
execution report and trace file. Adjust per-task memory requirements
and window size accordingly to maximize resource utilization.
*Describing the QC  measures*   

## Downstream Analysis

### Fst Calculations 
* ```VCFtools```  


### Annotation 
* ```Annovar```  

