FROM public.ecr.aws/glue/aws-glue-libs:5

# Java options for Livy compatibility
ENV LIVY_SERVER_JAVA_OPTS="--add-opens java.base/java.lang.invoke=ALL-UNNAMED --add-opens=java.base/java.nio=ALL-UNNAMED --add-opens=java.base/sun.nio.ch=ALL-UNNAMED --add-opens=java.base/sun.nio.cs=ALL-UNNAMED --add-opens=java.base/java.util.concurrent.atomic=ALL-UNNAMED"

# Download and setup Livy
ADD --chown=hadoop:hadoop https://dlcdn.apache.org/incubator/livy/0.8.0-incubating/apache-livy-0.8.0-incubating_2.12-bin.zip ./
RUN unzip apache-livy-0.8.0-incubating_2.12-bin.zip && \
    rm apache-livy-0.8.0-incubating_2.12-bin.zip && \
    mv apache-livy-0.8.0-incubating_2.12-bin livy && \
    mkdir -p livy/logs && \
    cat <<EOF >> livy/conf/livy.conf
livy.server.host = 0.0.0.0
livy.server.port = 8998
livy.spark.master = local
livy.repl.enable-hive-context = true
livy.spark.scala-version = 2.12
EOF

# Configure Delta Lake extensions in Spark defaults
RUN echo "spark.sql.extensions=io.delta.sql.DeltaSparkSessionExtension" >> /etc/spark/conf.dist/spark-defaults.conf && \
    echo "spark.sql.catalog.spark_catalog=org.apache.spark.sql.delta.catalog.DeltaCatalog" >> /etc/spark/conf.dist/spark-defaults.conf

# Install dependencies as root
USER root
RUN dnf update -y && dnf install -y krb5-devel gcc python3.11-devel

# Override Glue Data Catalog with local Derby metastore
COPY hive-site.xml /etc/spark/conf.dist/hive-site.xml
RUN chmod 644 /etc/spark/conf.dist/hive-site.xml

USER hadoop

# Install SparkMagic, JupyterLab and Delta Lake support
RUN export PATH=$HOME/.local/bin:$HOME/livy/bin/:$PATH && \
    printf "numpy<2\nIPython<=7.14.0\n" > /tmp/constraint.txt && \
    pip3.11 --no-cache-dir install --constraint /tmp/constraint.txt --user \
    jupyterlab==3.6.8 \
    IPython==7.14.0 \
    ipykernel==5.5.6 \
    sparkmagic==0.21.0 \
    delta-spark==3.2.0 \
    pyarrow && \
    jupyter-kernelspec install --user $(pip3.11 show sparkmagic | grep Location | cut -d" " -f2)/sparkmagic/kernels/pysparkkernel && \
    jupyter server extension enable --user --py sparkmagic

# Create directories
RUN mkdir -p /home/hadoop/.local/bin /home/hadoop/notebooks

# Copy entrypoint script
COPY --chown=hadoop:hadoop entrypoint.sh /home/hadoop/.local/bin/entrypoint.sh
RUN chmod +x /home/hadoop/.local/bin/entrypoint.sh

# Download SparkMagic config
ADD --chown=hadoop:hadoop https://raw.githubusercontent.com/jupyter-incubator/sparkmagic/refs/heads/master/sparkmagic/example_config.json .sparkmagic/config.json

# Update PATH
ENV PATH=/home/hadoop/.local/bin:/home/hadoop/livy/bin/:$PATH

EXPOSE 8888 8998

ENTRYPOINT ["/home/hadoop/.local/bin/entrypoint.sh"]
