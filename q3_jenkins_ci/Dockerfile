FROM jenkins/jenkins:lts-jdk21
RUN jenkins-plugin-cli --plugins git
USER root
RUN git config --system --add safe.directory '*'
USER jenkins
ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false -Dhudson.plugins.git.GitSCM.ALLOW_LOCAL_CHECKOUT=true -Dhudson.plugins.git.GitStatus.NOTIFY_COMMIT_ACCESS_CONTROL=disabled"
COPY job.xml /usr/share/jenkins/ref/jobs/student-portal-site/config.xml
