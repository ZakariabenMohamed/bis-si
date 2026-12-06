import jenkins.model.*
import hudson.security.*

def j = Jenkins.get()
def user = System.getenv('JENKINS_ADMIN_ID') ?: 'admin'
def pass = System.getenv('JENKINS_ADMIN_PASSWORD') ?: 'admin123'

def realm = new HudsonPrivateSecurityRealm(false)
realm.createAccount(user, pass)
j.setSecurityRealm(realm)

def strategy = new FullControlOnceLoggedInAuthorizationStrategy()
strategy.setAllowAnonymousRead(false)
j.setAuthorizationStrategy(strategy)
j.save()
