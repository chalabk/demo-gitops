pipeline {
  agent any
  options { disableConcurrentBuilds() }
  environment {
    PATH = "${env.HOME}/.crc/bin/oc:/opt/homebrew/bin:${env.PATH}"
    KUBECONFIG = "${env.WORKSPACE}@tmp/kubeconfig"
    IMAGE = "image-registry.openshift-image-registry.svc:5000/terraform-demo/web"
  }
  stages {
    stage('Build image') {
      steps {
        withCredentials([string(credentialsId: 'openshift-token', variable: 'TOKEN')]) {
          sh '''
            oc login --token="$TOKEN" --server=https://api.crc.testing:6443 --insecure-skip-tls-verify=true
            oc start-build web --from-dir=src --follow --wait -n terraform-demo
            oc tag web:latest web:$BUILD_NUMBER -n terraform-demo
          '''
        }
      }
    }
    stage('Update GitOps') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'github', usernameVariable: 'GH_USER', passwordVariable: 'GH_TOKEN')]) {
          sh '''
            sed -i '' "s|newTag: .*|newTag: '$BUILD_NUMBER'|" deploy/overlays/dev/kustomization.yaml
            git -c user.name=Jenkins -c user.email=jenkins@localhost commit -m "Deploy build $BUILD_NUMBER" deploy/overlays/dev/kustomization.yaml
            git -c credential.helper= -c credential.helper='!f() { echo username=$GH_USER; echo password=$GH_TOKEN; }; f' push origin HEAD:main
          '''
        }
      }
    }
  }
}
