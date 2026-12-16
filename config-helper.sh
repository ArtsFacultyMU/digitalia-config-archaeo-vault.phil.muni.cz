#!/bin/bash

if [[ $1 == "--help" || $1 == "-h" ]]; then
	echo "Usage: config-helper.sh [context]"
	echo "Default value is \"local\""
	exit
fi

context=${1:-"local"}

# get drupal pod
drupal_pod=$(kubectl --context $context get pods -l app=drupal -o name | head -1 | sed -e 's/pod\///')

echo $drupal_pod

# export config
kubectl --context $context exec ${drupal_pod} -- /bin/bash -c 'drush cex -y'

# remove previous config
rm -r ./configs/*

# copy config
kubectl exec --context $context $drupal_pod -- tar cf - -C /var/www/drupal/config/sync . | tar xf - -C ./configs

# copy composer files
kubectl --context $context cp ${drupal_pod}:/var/www/drupal/composer.json ./composer.json
kubectl --context $context cp ${drupal_pod}:/var/www/drupal/composer.lock ./composer.lock
