# start from the rstudio/plumber image
FROM rstudio/plumber

# install the linux libraries needed for plumber
RUN apt-get update -qq && apt-get install -y  libssl-dev  libcurl4-gnutls-dev  libpng-dev pandoc 
    
    
# install plumber, GGally
RUN R -e "install.packages(c('tidyverse', 'tidymodels', 'janitor', 'httr', 'ranger', 'plumber'))"

# copy myAPI.R from the current directory into the container
COPY scripts/myAPI.R scripts/myAPI.R
COPY data/ussuperstoredata.xls data/ussuperstoredata.xls
COPY data/store_df.rds data/store_df.rds
COPY data/final_fit.rds data/final_fit.rds

# open port to traffic
EXPOSE 8000

# when the container starts, start the myAPI.R script
ENTRYPOINT ["R", "-e", \
    "pr <- plumber::plumb('scripts/myAPI.R'); pr$run(host='0.0.0.0', port=8000)"]
