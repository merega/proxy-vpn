#!/usr/bin/env bash 

#set -o verbose
#set -x
LINK_PATH=`readlink -f $0`
RUN_PATH=`dirname $LINK_PATH`
cd $RUN_PATH
RUN_DIR=`dirname $0`/jq-linux-amd64
PROXY_IMAGE=registry.mycompany.com/fdp/proxyvpn:latest
PROXY_NAME=proxy
WEB_CHECK=http://ip-api.com/json
#JQ_SELECT=`$RUN_DIR -r '.countryCode+" - "+.city'`

if [ ! -f /etc/cron.d/proxyvpn ]; then
    cp conf/cron/proxyvpn /etc/cron.d/
fi

declare -A ALLCOUNTRY

ALLCOUNTRY[so]="4291"
ALLCOUNTRY[pk]="4292"
ALLCOUNTRY[mm]="4293"
ALLCOUNTRY[tn]="4294"
ALLCOUNTRY[mx]="4295"
ALLCOUNTRY[be]="4296"
ALLCOUNTRY[de]="4297"
ALLCOUNTRY[ee]="4298"
ALLCOUNTRY[in]="4299"
ALLCOUNTRY[it]="4300"
ALLCOUNTRY[lv]="4301"
ALLCOUNTRY[se]="4302"
ALLCOUNTRY[ve]="4303"
ALLCOUNTRY[ge]="4304"
ALLCOUNTRY[sg]="4305"
ALLCOUNTRY[ro]="4306"
ALLCOUNTRY[au]="4307"
ALLCOUNTRY[cl]="4308"
ALLCOUNTRY[fr]="4309"
ALLCOUNTRY[jp]="4310"
ALLCOUNTRY[kr]="4311"
ALLCOUNTRY[nz]="4312"
ALLCOUNTRY[za]="4313"
ALLCOUNTRY[ca]="4314"
ALLCOUNTRY["ca-on"]="4315"
ALLCOUNTRY[us]="4316"
ALLCOUNTRY[no]="4317"
ALLCOUNTRY[fi]="4318"
ALLCOUNTRY[lt]="4319"
ALLCOUNTRY[gb]="4320"
ALLCOUNTRY[nl]="4321"
ALLCOUNTRY[us-nj]="4322"
ALLCOUNTRY[ar]="4323"
ALLCOUNTRY[at]="4324"
ALLCOUNTRY[az]="4325"
ALLCOUNTRY[bd]="4326"
ALLCOUNTRY[bg]="4327"
ALLCOUNTRY[br]="4328"
ALLCOUNTRY[ch]="4329"
ALLCOUNTRY[co]="4330"
ALLCOUNTRY[cz]="4331"
ALLCOUNTRY[dk]="4332"
ALLCOUNTRY[ng]="4333"
ALLCOUNTRY[si]="4334"
ALLCOUNTRY[lu]="4335"
ALLCOUNTRY[cn]="4336"
ALLCOUNTRY[ph]="4337"
ALLCOUNTRY[id]="4338"
ALLCOUNTRY[uz]="4339"
ALLCOUNTRY[mt]="4340"
ALLCOUNTRY[pl]="4341"
ALLCOUNTRY[es]="4342"
ALLCOUNTRY[kz]="4343"
ALLCOUNTRY[pt]="4344"
ALLCOUNTRY[vn]="4345"
ALLCOUNTRY[my]="4346"
ALLCOUNTRY[th]="4347"
ALLCOUNTRY[pe]="4348"
ALLCOUNTRY[ie]="4349"
ALLCOUNTRY[tr]="4350"
ALLCOUNTRY[sk]="4351"
ALLCOUNTRY[gr]="4352"
ALLCOUNTRY[hu]="4353"
ALLCOUNTRY[im]="4354"
ALLCOUNTRY[ua]="4355"
ALLCOUNTRY[ec]="4356"
ALLCOUNTRY[ke]="4357"
ALLCOUNTRY[ci]="4358"
ALLCOUNTRY[gh]="4359"
ALLCOUNTRY[tz]="4360"
ALLCOUNTRY[is]="4361"
ALLCOUNTRY[us-pa]="4362"
ALLCOUNTRY[eg]="4363"
ALLCOUNTRY[ma]="4364"
ALLCOUNTRY[et]="4365"
ALLCOUNTRY[dz]="4366"
ALLCOUNTRY[sn]="4367"
ALLCOUNTRY[us-oh]="4368"
ALLCOUNTRY[qa]="4369"
ALLCOUNTRY[sa]="4370"
ALLCOUNTRY[ae]="4371"
ALLCOUNTRY[kw]="4372"
ALLCOUNTRY[il]="4373"
ALLCOUNTRY[bh]="4374"
ALLCOUNTRY[om]="4375"
ALLCOUNTRY[jo]="4376"
#ALLCOUNTRY[cm]="4359"
#ALLCOUNTRY[bf]="4360"
#ALLCOUNTRY[zm]="4361"
#ALLCOUNTRY[bj]="4362"

#for key in "${!ALLCOUNTRY[@]}"; do
#  echo "${ALLCOUNTRY[$key]} $key"
#done

stopProxy() {
docker ps |grep --silent $PROXY_NAME-$1
if [ $? -eq 0 ]; then
    echo "stop $PROXY_NAME-$1"
    docker stop $PROXY_NAME-$1

fi
}    

startProxy() {
docker ps |grep --silent $PROXY_NAME-$2
if [ $? -eq 0 ]; then
    echo "stop $PROXY_NAME-$2"
    docker stop $PROXY_NAME-$2

fi

echo "start $PROXY_NAME-$2"
#docker pull $PROXY_IMAGE
docker run \
    --rm -p $1:8888 \
    --cap-add=NET_ADMIN --device /dev/net/tun \
    --name $PROXY_NAME-$2 \
    --dns 8.8.8.8 \
    -e COUNTRY=$2 \
    --network fdp-net \
    -d $PROXY_IMAGE
}

case "$1" in
    deploy|start|restart)
    if [ -z $2 ]; then 
    for key in "${!ALLCOUNTRY[@]}"; do
	startProxy ${ALLCOUNTRY[$key]} $key
    done
    else
	if [[ -v ALLCOUNTRY[$2] ]]; then
	    #echo "search '$2': ${ALLCOUNTRY[$2]}"
	    startProxy ${ALLCOUNTRY[$2]} $2
	else
	    echo "not found '$2'"
	fi 
    fi
    ;;
    stop)
    if [ -z $2 ]; then
	for key in "${!ALLCOUNTRY[@]}"; do
	    stopProxy $key
	done
    else
	stopProxy $2
    fi
    ;;
    status|ls|ps)
	docker ps |grep $PROXY_NAME-
    ;;
    check)
    if [ -z $2 ]; then
	for key in "${!ALLCOUNTRY[@]}"; do
	  echo "check $key"
	  curl --silent --proxy localhost:"${ALLCOUNTRY[$key]}" $WEB_CHECK |$RUN_DIR -r '.countryCode+" - "+.city' #|| echo "ERROR"
	  #echo -e " \n"
	  sleep 1
	done
    else
	if [[ -v ALLCOUNTRY[$2] ]]; then
	    curl --silent --proxy localhost:${ALLCOUNTRY[$2]} $WEB_CHECK |$RUN_DIR -r '.countryCode+" - "+.city' #|| echo "ERROR"
	    #echo -e "\n"
	else
	    echo "not found country $2 for check"
	fi
    fi
    ;;

    conf|config)
    if [ -z $2 ]; then
	for key in "${!ALLCOUNTRY[@]}"; do
	  echo "config $key"
	  docker exec -it $PROXY_NAME-$key grep "^config" /etc/openvpn/$key.conf
	done
    else
	if [[ -v ALLCOUNTRY[$2] ]]; then
	    docker exec -it $PROXY_NAME-$2 grep "^config" /etc/openvpn/$2.conf
	else
	    echo "not found country $2 for config"
	fi
    fi
    ;;

    pass)
    if [ -z $2 ]; then
	for key in "${!ALLCOUNTRY[@]}"; do
	  echo "config $key"
	  docker exec -it $PROXY_NAME-$key grep "^auth-user-pass" /etc/openvpn/$key.conf
	done
    else
	if [[ -v ALLCOUNTRY[$2] ]]; then
	    docker exec -it $PROXY_NAME-$2 grep "^auth-user-pass" /etc/openvpn/$2.conf
	else
	    echo "not found country $2 for config"
	fi
    fi
    ;;

    log)
    if [[ ! -z $2 ]]; then
	if [[ -v ALLCOUNTRY[$2] ]]; then
	    echo "log $2"
	    docker exec -it $PROXY_NAME-$2 tail /var/log/$2.openvpn.log
	else
	    echo "not found $2"
	fi
    else
	echo "enter ISO code"
    fi
    ;;

    exec|it|open)
    if [[ ! -z $2 ]]; then
	if [[ -v ALLCOUNTRY[$2] ]]; then
	    docker exec -it $PROXY_NAME-$2 bash
	else
	    echo "not found $2"
	fi
    else
	echo "enter ISO code"
    fi
    ;;    
    fix)
    for key in "${!ALLCOUNTRY[@]}"; do
	#docker exec -it $PROXY_NAME-$key grep "^auth-user-pass" /etc/openvpn/$key.conf
	./run-proxy.sh log $key |grep --silent "Cannot resolve host address:"
	    if [ $? -eq 0 ]; then
		echo "Restarting $key:"
		./run-proxy.sh restart $key
	    fi
	done
    ;;
esac

