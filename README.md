# dbt & Streamlit on Snowflake: A Modern Analytics Workflow

This repository demonstrates a complete, end-to-end analytics workflow on Snowflake, combining the power of dbt Core for data transformation with a Streamlit application for data interaction. The entire platform is managed and deployed via automated CI/CD pipelines using Azure DevOps.

This project showcases a modern, software engineering-centric approach to analytics, where both data models and data applications are version-controlled, tested, and deployed automatically.

## Core Components

This mono-repo houses two key components that work together:

1.  **`dbt_transformations/`**: A comprehensive dbt Core project with a multi-layered data modeling approach (staging, marts). It includes a `deployment.yml` file for scheduling dbt jobs via a dbt Cloud-compatible scheduler.
2.  **`streamlit_apps/`**: A reusable Streamlit application designed to be deployed directly into Snowflake, providing an interactive front-end for the data transformed by dbt.

## Key Features

### 1. Automated Streamlit Deployments to Snowflake

The cornerstone of this project is the fully automated CI/CD pipeline for deploying the Streamlit application to Snowflake. This is a sophisticated GitOps workflow managed by Azure DevOps.

*   **Multi-Stage Pipeline**: The `azure-pipelines-streamlit.yml` defines a full build and release pipeline that automatically deploys the application to `DEV`, `QA`, or `PROD` environments based on the source Git branch (`dev`, `qa`, `main`).
*   **Templated Deployments**: The logic for deploying to an environment is encapsulated in a reusable template (`templates/deploy-streamlit-template.yml`). This ensures consistency and reduces code duplication.
*   **Secure and Robust Deployment**: The deployment process is hardened for production use:
    *   It uses **JWT authentication** with a private key to connect to Snowflake securely.
    *   It leverages the **Snowflake CLI** to perform the `snow streamlit deploy --replace` command, ensuring atomic and reliable application updates.
    *   It automatically **restores access grants** to the Streamlit application after each deployment, as the `--replace` command wipes existing permissions.
    *   It **injects environment-specific variables** into the application code at build time, allowing the same codebase to run across different environments.

### 2. dbt for Rigorous Data Transformation

The `dbt_transformations/` project demonstrates a structured and scalable approach to data modeling in Snowflake.

*   **Layered Modeling**: The models are organized into `staging` and `marts` layers, a best practice that promotes modularity and reusability.
*   **Source-Driven Structure**: The staging models are further organized by their source system (e.g., `hris_system`, `telephony_system`), making the project easy to navigate and maintain.
*   **Automated Scheduling**: The `deployment.yml` file provides a declarative way to define dbt job schedules, including a mix of incremental and full-refresh runs for different data domains. This file can be imported into a tool like dbt Cloud or a custom scheduler to operationalize the transformations.

## How to Use

### dbt Transformations

1.  **Configure Profile**: Set up your `profiles.yml` file to connect to your Snowflake account.
2.  **Install Dependencies**: Run `dbt deps` to install any required packages.
3.  **Run Models**: Execute `dbt run` to materialize the models in your Snowflake warehouse.
4.  **Test Models**: Execute `dbt test` to run the data quality tests.

### Streamlit Application Deployment

1.  **Set up Azure DevOps**: Configure an Azure DevOps project with the necessary variable groups (`SnowflakeStreamlitVariables`) and secure files to store your Snowflake credentials.
2.  **Create Pipelines**: Create a new pipeline from the `azure-pipelines-streamlit.yml` file.
3.  **Trigger Deployment**: Committing changes to the `dev`, `qa`, or `main` branches will automatically trigger a deployment to the corresponding Snowflake environment.
