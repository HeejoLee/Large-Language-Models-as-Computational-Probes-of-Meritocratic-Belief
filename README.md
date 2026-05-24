## Large Language Models as Computational Probes of Meritocratic Belief: Cross-Linguistic Variation Across Korean and English Prompts

### Repository Structure

- `CulturalMeasurement_replication.ipynb` — Python code for the LLM experiment. Includes prompt administration, response parsing, structured scoring analysis (OLS regression, t-tests, within-condition SD), and free-response vector-based sensitivity analysis for GPT-4o and DeepSeek-V3.1.

- `WVSbenchmark_replication.R` — R code for the World Values Survey benchmark analysis. Includes weighted descriptive statistics, item-level t-tests, and weighted regression using WVS Wave 7 data for South Korea and the United States.

### Setup

**Python (LLM experiment):**
- Set environment variables before running:
  - `AZURE_API_KEY`: Your Azure OpenAI API key
  - `AZURE_ENDPOINT`: Your Azure API endpoint

**R (WVS benchmark):**
- Download WVS Wave 7 data (.dta format) from [www.worldvaluessurvey.org](https://www.worldvaluessurvey.org) and place the file in the `data/` directory.

### Data Availability

- LLM experimental outputs are included in this repository.
- WVS data must be downloaded separately due to licensing restrictions.
