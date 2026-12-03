# start from the rstudio/plumber image
FROM rstudio/plumber

# install the linux libraries needed for plumber
RUN apt-get update -qq && apt-get install -y  libssl-dev  libcurl4-gnutls-dev  libpng-dev pandoc 
    
    
# install plumber, GGally
RUN R -e "install.packages(c('tidyverse', 'tidymodels', 'janitor', 'httr', 'ranger', 'plumber'))"

# copy myAPI.R from the current directory into the container
COPY zhking_store_api/plumber.R zhking_store_api/plumber.R
COPY data/ussuperstoredata.xls data/ussuperstoredata.xls

# open port to traffic
EXPOSE 8000

# when the container starts, start the myAPI.R script
ENTRYPOINT ["R", "-e", \
    "pr <- plumber::plumb('myAPI.R'); pr$run(host='0.0.0.0', port=8000)"]
