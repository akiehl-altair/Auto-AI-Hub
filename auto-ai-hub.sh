#!/usr/bin/env bash
#CONFIGURATION:
hubversion="2609.0.1"
####################### DO NOT EDIT BELOW THIS LINE #######################
#VARIABLES
PREFIXHOSTNAME="auto-ai-hub"
VERBOSE=0
CREDLIC=0
AUTHCODE=0
SKIPDOCKER=0
TRACE=0
PORTLIC="6200"
HOSTLIC="127.0.0.1"
CombinedHostname=""
SUFFIXHOSTNAME="local"


#FUNCTIONS
#DOCUMENTATION
declare documents='startsplash'
function startsplash () {
#welcome banner
printf "\n"
echo "Auto-AI-Hub Setup script"
echo "SIEMENS - Anthony Kiehl"
echo "Version 2.1 - 12/2/26 Feature Update"
echo "Version 2.0 - 11/5/26 Prod Release"
echo "Version 1.2 - 8/5/26 Feature Update"
echo "Version 1.0 - 6/9/26 Initial Release"
echo "Special thanks to: Helge H, Sebastian L, Geetha T"
echo "Auto-AI-hub version "
echo "License: AGPL 3.0 or better"
echo "======================================================================"
sleep 1
}

declare echodocs='helpfile'
function helpfile () {
      echo ''
      echo 'Usage:'
      echo ' auto-ai-hub.sh <parameters>'
      echo ''
      echo 'Create an AI-Hub automatically.'
      echo ''
      echo 'Options:'
      echo ' -u, --username=<username>          MANDATORY. Specify the linux username that will operate the AI-Hub'
      echo ' -p, --password=<aihub_password>    MANDATORY. Admin password cannot contain special characters or spaces'
      echo ' -w, --webprefix=<string>           MANDATORY. Unique subdomain webaddress prefix to URL for AI-Hub'          
      echo ' -d, --directory=<path>             The directory to install into, by default will install to user home folder'
      echo " -H, --hostname=<hostname>          This is the hostname to the license server. Defaults to ${HOSTLIC}"
      echo " -P, --port=<port>                  Network port number for the license server.  Defaults to ${PORTLIC}"    
      echo ' -L, --TLD=<string>                 Use real fully qualified domain. Ex: "example.com" or "school.edu".  Defaults to simply ".local"'          
      echo ' -c, --credentials                  Prompts user for license login.  Ignores license hostname and port'
      echo ' -a, --auth                         Enables auth code license.  Ignores credentials, license, hostname and port'
      echo ' -s, --skipdocker                   Skips the docker installation'
      echo ' -v, --verbose                      Run the command with extra output'
      echo " -V, --version                      Specify exact version of hub.  Defaults to ${hubversion}"	  
      echo ' -t, --trace                        Run the command with trace ouput'
      echo ' -h, --help                         Displays this help document as output'
      echo 'Examples:'
      echo 'auto-ai-hub.sh -u=ingo -p=agoodpassword -w=auto-ai-hub'
      echo 'auto-ai-hub.sh -u=ingo -p=agoodpassword -d=/opt/autoaihub -w=auto-ai-hub -H=10.0.15.100 -P=6201'
      echo 'auto-ai-hub.sh --username=ingo --password=agoodpassword --webprefix=ingotesthub --credentials --verbose'
      echo 'auto-ai-hub.sh --username=ingo --password=agoodpassword --webprefix=ingoprodhub --TLD=example.com --auth --verbose'
}

#exit documentation
declare exitdocs='endfile'
function endfile () {
echo ""
echo "============================================================="
echo "Auto-AI-Hub Setup Completed!"
echo "-------------------------------------------------------------"
echo "Please save the following information somewhere securely:"
echo "AI-Hub Hostname: ${CombinedHostname}"
echo "AI-Hub IP Address: ${FunctionalAddress}"
echo "AI-Hub login/password:  admin/${ADMINPASSWORD}"
echo "Please wait 5-10 minutes for the system to fully startup"
echo "-------------------------------------------------------------"
echo "YOU WILL ALMOST CERTAINLY NEED TO ADD THE FOLLOWING LINE"
echo "OF HOSTNAMES TO YOUR PC/LAPTOP \"HOSTS\" FILE TO USE THE AI-HUB"
echo "-------------------------------------------------------------"
echo "${FunctionalAddress}       ${CombinedHostname}"
echo ""
echo "-------------------------------------------------------------"
echo "When completed, browse to https://${CombinedHostname}"
echo "If you need to turn off the AI-Hub or restart the system, use docker compose down"
echo "If you elected to use \"AUTHCODE\" with -a or --auth, you must now generate the code"
echo "at https://altairone.com/marketplace and after this, shutdown the AI-Hub"
echo "While it is offline, add the auth code to the prod/.env file and at this"
echo "entry in the file:  \"LICENSE_UNIT_MANAGER_AUTH_CODE=\""


echo "============================================================="
echo ""
}

#standard logging function
declare echolog='logverbose'
function logverbose () { 
if [ "${TRACE}" -eq 1 ]; then set; printf "===================================\n"; fi 
if [ "${VERBOSE}" -eq 1 ]; then echo "$@"; printf "\n"; fi 
sleep 1
}

#END OF FUNCTIONS


#SYSTEM AUDITS
#startup reqs
[ $# -eq 0 ] && { $echodocs; exit 1; }
[ "$(whoami)" = root ] || { echo 'You must first become root with sudo su - '; exit 1; }


#PARAMETER PARSING
#check the arguements manually and shift the values to parse them all
for i in "$@"; do
  case $i in
  
    -u=*|--username=*)
      AIHUBUSER="${i#*=}"
      if id "${AIHUBUSER}" &>/dev/null; then
        $echolog "User exists"
      else 
        echo "User ${AIHUBUSER} does not exist"
        exit 1
      fi
        shift # past argument=value
      ;;
      
    -p=*|--password=*)
      if [[ "${i#*=}" =~ ^[a-zA-Z][a-zA-Z0-9_.-]*$ ]]; then
        ADMINPASSWORD="${i#*=}"
      else
        echo 'For the passphrase you are only allowed to use basic characters a-zA-Z0-9 _ . -'
        exit 1
      fi
      shift # past argument=value
      ;;
      
    -d=*|--directory=*)
      HOMEDIRECTORY="${i#*=}"
      if [ ! -d "${HOMEDIRECTORY}" ]; then
         echo "Please pick a real directory and use absolute path, not relative."
         exit 1
      fi      
      shift # past argument=value
      ;;
      
    -H=*|--hostname=*)

      if [[ "${i#*=}" =~ ^[a-zA-Z0-9_.-]+$ ]]; then
        HOSTLIC="${i#*=}"
      else
        echo 'For the license hostname you are only allowed to use basic characters a-z A-Z 0-9 _ . -'
        exit 1
      fi
      shift # past argument=value
      ;;
      
    -P=*|--port=*)

      if [[ "${i#*=}" =~ ^[0-9]+$ ]]; then
        PORTLIC="${i#*=}"
      else
        echo 'For the port number you are only allowed to use numbers'
        exit 1
      fi
      shift # past argument=value
      ;;
      
    -w=*|--webprefix=*)

      if [[ "${i#*=}" =~ ^[a-zA-Z0-9_.-]+$ ]]; then
      PREFIXHOSTNAME="${i#*=}"
      else
        echo 'For the hostname prefix you are only allowed to use basic characters a-z A-Z 0-9 . -'
        exit 1
      fi
      shift # past argument=value
      ;;    
    
    -L=*|--TLD=*)

      if [[ "${i#*=}" =~ ^[a-zA-Z0-9_.-]+$ ]]; then
      SUFFIXHOSTNAME="${i#*=}"
      else
        echo 'For the hostname TLD you are only allowed to use basic characters a-z A-Z 0-9 . -'
        exit 1
      fi
      shift # past argument=value
      ;;    
      
    -c|--credentials)
      CREDLIC=1
      shift # past argument=value
      ;;

    -a|--auth)
      AUTHCODE=1
      shift # past argument=value
      ;;
        
    -s|--skipdocker)
      if ! docker compose version; then
        echo "Docker compose is not installed, you cannot skip this installation"
        exit 1
      fi
      $echolog "Docker Compose is already installed, and user opted to skip reinstalling."
      SKIPDOCKER=1
      shift # past argument=value
      ;;

    -v|--verbose)
      VERBOSE=1
      shift # past argument with no value
      ;;
	  
    -V=*|--version=*)

      if [[ "${i#*=}" =~ ^[0-9_.]+$ ]]; then
      hubversion="${i#*=}"
      else
        echo 'For the version number you are only allowed to use numbers and period 0-9 .'
        exit 1
      fi
	  if wget --spider --quiet "https://docs.rapidminer.com/assets/download/hub/rapidminer-ai-hub-${hubversion}-docker-compose-template-prod.zip"; then
	  	 echo "Version located successfully."
	  else
	     echo "Could not locate https://docs.rapidminer.com/assets/download/hub/rapidminer-ai-hub-${hubversion}-docker-compose-template-prod.zip"
		 exit 1
	  fi
      shift # past argument=value
      ;;    
  
    -t|--trace)
      TRACE=1
      shift # past argument with no value
      ;;
      
    -h|--help)
      $echodocs
      exit 0
      ;;
      
    --*|-*)
      echo "Unknown option $i"
      exit 1
      ;;

    *)
      echo "Did not understand $i"
      exit 1
      ;;
    
      
  esac
done

#MAIN LOGIC
#validate parameters
if [[ -z  "${AIHUBUSER}" || -z "${ADMINPASSWORD}" ]]; then
  echo "ERROR: -u|--username and -p|--password are mandatory arguements."
  exit 1;
fi
if [[ -z "${PREFIXHOSTNAME}" ]]; then
  echo "ERROR: -w|--webprefix is a mandatory arguement."
  exit 1;
fi

if [[ -z "${HOMEDIRECTORY}" ]]; then
  HOMEDIRECTORY="/home/${AIHUBUSER}"
fi






#show starting banner
$documents
if [[ "${VERBOSE}" -eq 0 ]]; then
  echo "Starting Silent install.  Use -v|--verbose to view detailed output."
fi

#prepare workspace
$echolog "Setting up permissions for ${HOMEDIRECTORY} to ${AIHUBUSER}"
chown "${AIHUBUSER}":"${AIHUBUSER}" "${HOMEDIRECTORY}"

#check operating system
OperatingSystem=$(grep '^NAME=' /etc/os-release | cut -f 2 -d '"' | tr '[:lower:]' '[:upper:]')
$echolog "${OperatingSystem} detected"


#execute docker install with case
{ #try
case $OperatingSystem in

  "RED HAT ENTERPRISE LINUX")
    $echolog "Detected Red Hat operating system"
    if subscription-manager refresh; then
	  $echolog "Detected Entitlement registration."
	else
	  echo "Need Redhat Entitlement to continue, please use subscription-manager utility."
	  exit 1
	fi
    { #try
	  subscription-manager repos --enable codeready-builder-for-rhel-9-$(arch)-rpms
	  sudo dnf install -y https://dl.fedoraproject.org/pub/epel/epel-release-latest-9.noarch.rpm
	} || { #catch
      subscription-manager repos --enable rhel-10-for-$(arch)-extensions-rpms
      dnf install -y https://dl.fedoraproject.org/pub/epel/epel-release-latest-10.noarch.rpm	
	}  
	dnf install -y epel-release
    dnf update -y --nobest
    dnf upgrade -y --nobest
    dnf install -y --nobest --nogpgcheck curl wget vim unzip openssl git 
	dnf install -y --nobest --nogpgcheck haveged net-tools openssl
	dnf install -y kernel-modules-extra
	dnf -y install dnf-plugins-core
    if [ "${SKIPDOCKER}" = 0 ]; then     
      $echolog "Attempting to install docker"
      dnf remove -y docker docker-client docker-client-latest docker-common docker-latest docker-latest-logrotate docker-logrotate docker-engine podman runc
	  dnf config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo
      dnf update -y
      dnf install -y --nogpgcheck docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
      $echolog "Installed docker compose on RHEL"
    else
     $echolog "Docker was not reinstalled because SKIPDOCKER was set"
    fi
  ;;

    "ORACLE LINUX SERVER")
    $echolog "Detected Oracle operating system"    
    dnf update -y
    dnf upgrade -y
    sudo dnf config-manager --set-enabled crb
    dnf install -y epel-release
    dnf install -y --nogpgcheck curl wget vim unzip openssl git haveged net-tools certbot openssl
    if [ "${SKIPDOCKER}" = 0 ]; then     
      $echolog "Attempting to install docker"
      dnf remove -y docker docker-client docker-client-latest docker-common docker-latest docker-latest-logrotate docker-logrotate docker-engine podman runc
      dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
      sed -i 's/rhel/centos/g' /etc/yum.repos.d/docker-ce.repo
      dnf update -y
      dnf install -y --nogpgcheck docker-ce docker-ce-cli containerd.io
      $echolog "Installed docker compose on Oracle"
    else
     $echolog "Docker was not reinstalled because SKIPDOCKER was set"
    fi
  ;;



"AMAZON LINUX")
    $echolog "Detected Amazon Linux operating system"   
    awstimezone=$(timedatectl | grep "Time zone" | tr -s " " | cut -f 4 -d ' ')
    if [ "${awstimezone}" = 'n/a' ]; then
        timedatectl set-timezone Etc/UTC
    fi
    dnf update -y
    dnf upgrade -y
    dnf install -y --nogpgcheck spal-release
    dnf install -y --nogpgcheck wget vim unzip openssl certbot git unzip openssl haveged net-tools   
    if [ "${SKIPDOCKER}" = 0 ]; then     
      $echolog "Attempting to install docker"
      dnf install -y --nogpgcheck docker
      dnf install -y --nogpgcheck docker-compose.x86_64 --allowerasing
      $echolog "Installed docker compose on Rocky Linux"
    else
     $echolog "Docker was not reinstalled because SKIPDOCKER was set"
    fi
  ;;


  "ROCKY LINUX")
    $echolog "Detected Rocky operating system"    
    dnf update -y
    dnf upgrade -y
    sudo dnf config-manager --set-enabled crb
    dnf install -y --nogpgcheck epel-release
    dnf install -y --nogpgcheck haveged dnf-utils curl wget vim unzip openssl mod_ssl certbot net-tools git --allowerasing        
    if [ "${SKIPDOCKER}" = 0 ]; then     
      $echolog "Attempting to install docker"
      dnf remove -y docker*
      dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
      dnf update -y --allowerasing
      dnf -y install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin --allowerasing
      $echolog "Installed docker compose on Rocky Linux"
    else
     $echolog "Docker was not reinstalled because SKIPDOCKER was set"
    fi
  ;;

  "UBUNTU")
    $echolog "Detected Ubuntu operating system"    
    DEBIAN_FRONTEND=noninteractive apt-get update -y
    DEBIAN_FRONTEND=noninteractive apt-get upgrade -y
    DEBIAN_FRONTEND=noninteractive apt-get install -y unzip curl wget net-tools vim ca-certificates certbot net-tools gnupg lsb-release haveged openssl git
    if [ "${SKIPDOCKER}" = 0 ]; then 
      $echolog "Attempting to install docker"
      DEBIAN_FRONTEND=noninteractive apt-get remove -y docker docker.io containerd runc
      DEBIAN_FRONTEND=noninteractive apt-get autoremove -y
      curl -kfsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --batch --yes --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
      echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
      DEBIAN_FRONTEND=noninteractive apt-get update -y
      DEBIAN_FRONTEND=noninteractive apt-get install -y docker-ce docker-ce-cli containerd.io
      $echolog "Installed docker compose on Ubuntu"
    else
     $echolog "Docker was not reinstalled because SKIPDOCKER was set"
    fi
  ;;   

  *)
    echo "Non-supported operating system detected, please contact administrator."
    exit 1
  ;;
  
esac
} || { #catch
echo "Docker install case operation failed"
exit 1
}
$echolog "Enabling services"
systemctl enable --now docker
systemctl enable --now haveged
usermod -a -G docker "${AIHUBUSER}"

dockerver=$(docker --version | cut -d " " -f 3 | sed 's/,$//')
$echolog "Docker version $dockerver"



#download and install ai-hub via automation

$echolog "Downloading and installing AI-Hub"
$echolog "Downloading ${hubversion} from https://docs.rapidminer.com/assets/download/hub/rapidminer-ai-hub-${hubversion}-docker-compose-template-prod.zip"
wget -P "${HOMEDIRECTORY}" https://docs.rapidminer.com/assets/download/hub/rapidminer-ai-hub-"${hubversion}"-docker-compose-template-prod.zip --output-document="${HOMEDIRECTORY}"/rapidminer-ai-hub-"${hubversion}"-docker-compose-template-prod.zip
$echolog "Extracting data"
unzip -o "${HOMEDIRECTORY}"/rapidminer-ai-hub-"${hubversion}"-docker-compose-template-prod.zip -d "${HOMEDIRECTORY}"
ls "${HOMEDIRECTORY}"/prod
$echolog "Files staged in prod folder"

#timezone set to local maxchine
linuxtimezone=$(timedatectl | grep "Time zone" | tr -s " " | cut -f 4 -d ' ')
sed -i "s%TZ=UTC%TZ=${linuxtimezone}%g" "${HOMEDIRECTORY}"/prod/.env
$echolog "Configured TZ"

#create the cert folder if its not already there
mkdir -p "${HOMEDIRECTORY}"/my-certs
$echolog "Created my-certs folder"

#read the source and write it into the config
$echolog "Configuring hostnames"
CombinedHostname="${PREFIXHOSTNAME}.${SUFFIXHOSTNAME}"
sed -i "s%PUBLIC_DOMAIN=platform.rapidminer.com%PUBLIC_DOMAIN=${CombinedHostname}%g" "${HOMEDIRECTORY}"/prod/.env
sed -i "s%SSO_PUBLIC_DOMAIN=platform.rapidminer.com%SSO_PUBLIC_DOMAIN=${CombinedHostname}%g" "${HOMEDIRECTORY}"/prod/.env
$echolog "Hostnames set to ${CombinedHostname}"



#generate fresh keycloak secret
$echolog "Generating fresh keycloak secret..."
freshkeycloak="$(echo $RANDOM | md5sum | head -c 20; echo | base64)"
$echolog "$freshkeycloak"
sed -i "s/AUTH_SECRET=\"<AUTH-SECRET-PLACEHOLDER>\"/AUTH_SECRET=\"${freshkeycloak}\"/g" "${HOMEDIRECTORY}"/prod/.env

#generate active mq password
$echolog "Generating ActiveMQ password..."
activemqpassword="$(echo $RANDOM | md5sum | head -c 15)"
$echolog "${activemqpassword}"
sed -i "s/BROKER_ACTIVEMQ_PASSWORD=\"<SERVER-AMQ-PASS-PLACEHOLDER>\"/BROKER_ACTIVEMQ_PASSWORD=${activemqpassword}/g" "${HOMEDIRECTORY}"/prod/.env
$echolog "Platform admin creds configured"
sed -i "s/KC_BOOTSTRAP_ADMIN_PASSWORD=changeit/KC_BOOTSTRAP_ADMIN_PASSWORD=${ADMINPASSWORD}/g" "${HOMEDIRECTORY}"/prod/.env

#create jupyterhub secret
JupyterCryptKey=$(openssl rand -hex 32)
sed -i "s%JUPYTERHUB_CRYPT_KEY=\"<JUPYTERHUB-CRYPT-KEY-PLACEHOLDER>\"%JUPYTERHUB_CRYPT_KEY=""${JupyterCryptKey}""%g" "${HOMEDIRECTORY}"/prod/.env
$echolog "Jupyter Hub secret configured to $JupyterCryptKey"

#credentials license
if [ "$CREDLIC" -eq 1 ]; then
    echo "Please enter License Unit Manager User Name (email address for Siemens AltairOne):"
    read -r LicenseUser
    echo "Please carefully enter License Unit Manager Password (creds for Siemens AltairOne):"
    read -r -s LicenseUserPasswordfirst
    echo "Please re-enter password:"
    read -r -s LicenseUserPasswordsecond
    if [ "${LicenseUserPasswordfirst}" == "${LicenseUserPasswordsecond}" ]; then
                  echo "Password recorded"
                    LicenseUserPassword=${LicenseUserPasswordfirst}
    else
                    echo "Passwords did not match"
                    exit 1
    fi
    sed -i "s/LICENSE_UNIT_MANAGER_USER_NAME=/LICENSE_UNIT_MANAGER_USER_NAME=${LicenseUser}/g" "${HOMEDIRECTORY}"/prod/.env
    sed -i "s/LICENSE_PROXY_MODE=on_prem/LICENSE_PROXY_MODE=altair_one/g" "${HOMEDIRECTORY}"/prod/.env
    sed -i "s/LICENSE_UNIT_MANAGER_PASSWORD=/LICENSE_UNIT_MANAGER_PASSWORD=${LicenseUserPassword}/g" "${HOMEDIRECTORY}"/prod/.env
elif [ "${AUTHCODE}" -eq 1  ]; then
	#Altair Auth Code
	echo "Installing Altair Auth Code"
	sleep 1
	sed -i "s/LICENSE_PROXY_MODE=on_prem/LICENSE_PROXY_MODE=altair_one/g" "${HOMEDIRECTORY}"/prod/.env
	sed -i "s/LICENSE_UNIT_MANAGER_AUTHENTICATION_TYPE=credentials/LICENSE_UNIT_MANAGER_AUTHENTICATION_TYPE=auth_code/g" "${HOMEDIRECTORY}"/prod/.env
      sleep 1
	echo "Remember to generate your auth code at AltairOne Marketplace after pulling images and manually add to \".env\" file."
      echo "The server will need an authcode generated and added to \"LICENSE_UNIT_MANAGER_AUTH_CODE=\" which is inside of the \".env\" file."
      sleep 10      
else
#on prem license
    $echolog "User did not specify \"creds\" or \"auth\" as a command argument, defaulting to prem license server."
    
    LicensePath="${PORTLIC}"
    LicensePath+='@'
    LicensePath+="${HOSTLIC}"
    $echolog "Setting license data to ${LicensePath}"    
    sed -i "s%ALTAIR_LICENSE_PATH=%ALTAIR_LICENSE_PATH=${LicensePath}%g" "${HOMEDIRECTORY}"/prod/.env
fi
#setting machine details
LicenseAgentID="$(openssl rand -hex 4)-$(openssl rand -hex 2)-$(openssl rand -hex 2)-$(openssl rand -hex 2)-$(openssl rand -hex 6)"
$echolog "Machine ID = ${LicenseAgentID}"
sed -i "s/LICENSE_AGENT_MACHINE_ID=\"\"/LICENSE_AGENT_MACHINE_ID=\"${LicenseAgentID}\"/g" "${HOMEDIRECTORY}"/prod/.env
sed -i "s/LICENSE_AGENT_MACHINE_ID=\"00000000-0000-0000-0000-000000000000\"/LICENSE_AGENT_MACHINE_ID=\"${LicenseAgentID}\"/g" "${HOMEDIRECTORY}"/prod/.env
$echolog "License configured"

#Pano mac address creation for licensing
PanoGenMAC=$(openssl rand -hex 6|fold -w2|paste -sd: - | sed 's/^\S\S/66/g')

$echolog "Panopticon Generated MAC address = ${PanoGenMAC}"
sed -i "s/PANOPTICON_VIZAPP_CONTAINER_MAC_ADDRESS=\"<PANOPTICON-MAC-ADDRESS-PLACEHOLDER>\"/PANOPTICON_VIZAPP_CONTAINER_MAC_ADDRESS=\"${PanoGenMAC}\"/g" "${HOMEDIRECTORY}"/prod/.env

#custom cert fix
sed -i 's%CUSTOM_CA_CERTS_FILE=.*%CUSTOM_CA_CERTS_FILE=certificate.crt%g' "${HOMEDIRECTORY}"/prod/.env
$echolog "Added custom ca certs file"

#create the ssl directory
mkdir -p "${HOMEDIRECTORY}"/prod/ssl
mkdir -p "${HOMEDIRECTORY}"/prod/panopticon
$echolog "Created pano and ssl directories"
chown -R "${AIHUBUSER}":"${AIHUBUSER}" "${HOMEDIRECTORY}"/prod
chmod -R 750 "${HOMEDIRECTORY}"/prod
chmod a+rw "${HOMEDIRECTORY}"/prod/.env
chown -R 2011:0 "${HOMEDIRECTORY}"/prod/ssl/
chmod -R ug+w "${HOMEDIRECTORY}"/prod/ssl/
chmod -R o-rwx "${HOMEDIRECTORY}"/prod/ssl/
chown -R 2011:0 "${HOMEDIRECTORY}"/prod/panopticon/
chmod -R ug+w "${HOMEDIRECTORY}"/prod/panopticon/
chmod -R o-rwx "${HOMEDIRECTORY}"/prod/panopticon/
$echolog "Finished AI-Hub file staging"

#creating certificate authority
$echolog "Creating cryptography setup"

#collect networking data
MainAdapter=$(route | grep default | tr -s ' ' | cut -f 8 -d ' ')
FunctionalAddress=$(ip addr show "${MainAdapter}" | grep -w inet | awk '{print $2}' | sed "s%\/.*%%g")
$echolog "Network data"
$echolog "${MainAdapter} ${FunctionalAddress}"

#create ca cert and key
CASharedSubject="/C=US/O=RapidMiner/OU=${PREFIXHOSTNAME}/CN=${CombinedHostname}"
$echolog "Shared Subject is ${CASharedSubject}"
$echolog "Creating self signed root trust key and certificate"
openssl genpkey -out "${HOMEDIRECTORY}"/my-certs/ca-root.key -outform PEM -algorithm RSA -pkeyopt rsa_keygen_bits:4096
$echolog "Created private ca key, now creating ca root certificate"
openssl req -x509 -new -nodes -key "${HOMEDIRECTORY}"/my-certs/ca-root.key -sha256 -days 3650 -subj "${CASharedSubject}" -out "${HOMEDIRECTORY}"/my-certs/ca-root.crt
$echolog "Generating CSR"
openssl req -new -nodes -outform PEM -out "${HOMEDIRECTORY}"/my-certs/server.csr -newkey rsa:4096 -keyout "${HOMEDIRECTORY}"/my-certs/private.key -subj "${CASharedSubject}"

#create ca config
$echolog "Creating ext config"
cat >> "${HOMEDIRECTORY}"/my-certs/server.v3.ext << 'END'
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment
subjectAltName = @alt_names
[alt_names]
DNS.1 = <YOUR-SERVER-HOSTNAME>
IP.1 = <YOUR-SERVER-IP-ADDRESS>
END
$echolog "Updating external config to point to ${CombinedHostname} at ${FunctionalAddress}"
sed -i "s%<YOUR-SERVER-HOSTNAME>%${CombinedHostname}%g" "${HOMEDIRECTORY}"/my-certs/server.v3.ext
sed -i "s%<YOUR-SERVER-IP-ADDRESS>%${FunctionalAddress}%g" "${HOMEDIRECTORY}"/my-certs/server.v3.ext
$echolog "Created ext config:"
if [ $VERBOSE -eq 1 ]; then cat "${HOMEDIRECTORY}"/my-certs/server.v3.ext; fi #debug output
$echolog "Creating server certificate"
openssl x509 -req -in "${HOMEDIRECTORY}"/my-certs/server.csr -inform PEM -CA "${HOMEDIRECTORY}"/my-certs/ca-root.crt -CAform PEM -CAkey "${HOMEDIRECTORY}"/my-certs/ca-root.key -CAkeyform PEM -CAcreateserial -out "${HOMEDIRECTORY}"/my-certs/certificate.crt -outform PEM -days 1095 -sha256 -extfile "${HOMEDIRECTORY}"/my-certs/server.v3.ext 
if [ $VERBOSE -eq 1 ]; then ls -shalt "${HOMEDIRECTORY}"/my-certs/; fi #debug output
$echolog  "Cryptography complete."

#get the latest images
$echolog "Pulling images from repositories"
until su -g docker -c "docker compose -f ${HOMEDIRECTORY}/prod/docker-compose.yml pull"; do echo retrying; done

#run deployment-init to generate backend
$echolog "Starting Auto-AI-Hub deployment-init"
chown "${AIHUBUSER}":"${AIHUBUSER}" "${HOMEDIRECTORY}"/prod/docker-compose.yml
su -g docker -c "${HOMEDIRECTORY}/prod/yq -i '.services.keycloak.depends_on.keycloak-db.condition = \"service_started\"' ${HOMEDIRECTORY}/prod/docker-compose.yml" "${AIHUBUSER}"
su -g docker -c "docker compose -f ${HOMEDIRECTORY}/prod/docker-compose.yml up -d deployment-init" "${AIHUBUSER}"
$echolog "Finished deployment-init command spawning"
su -g docker -c "docker compose -f ${HOMEDIRECTORY}/prod/docker-compose.yml logs -f" "${AIHUBUSER}" | while read -r LOGLINE
do
    echo "$LOGLINE"
    [[ "${LOGLINE}" == *"deployment-init-1 exited with code"* ]] && echo "!!!executing changes based on logs!!!" && su -g docker -c "docker compose -f ${HOMEDIRECTORY}/prod/docker-compose.yml down" "${AIHUBUSER}"
done
$echolog "Deployment-init complete."

#move certificates to proper folder
$echolog "Staging Certificates"
cp "${HOMEDIRECTORY}"/my-certs/private.key "${HOMEDIRECTORY}"/prod/ssl/
$echolog "Merging root trust"
cat "${HOMEDIRECTORY}"/my-certs/certificate.crt "${HOMEDIRECTORY}"/my-certs/ca-root.crt >> "${HOMEDIRECTORY}"/prod/ssl/certificate.crt
if [ $VERBOSE -eq 1 ]; then cat "${HOMEDIRECTORY}"/prod/ssl/certificate.crt; sleep 1; fi #debug output


#run prepare-cust-ca.sh
$echolog "Executing prepare-cust-ca.sh"
cd "${HOMEDIRECTORY}"/prod || exit 1
bash ./prepare-cust-ca.sh
chown "${AIHUBUSER}":"${AIHUBUSER}" "${HOMEDIRECTORY}"/prod/docker-compose.yml
$echolog "Prepare-cust-ca.sh completed."

#start the aihub for usage
$echolog "Starting up AI-Hub"
su -g docker -c "docker compose -f ${HOMEDIRECTORY}/prod/docker-compose.yml up -d" "${AIHUBUSER}"
$echolog "Script complete"
if [ $VERBOSE -eq 1 ]; then echo "Checking container states"; sleep 5; docker ps; fi #debug output

#EXIT DOCUMENTATION
$exitdocs
exit 0
