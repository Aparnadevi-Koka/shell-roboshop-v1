#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"
domain_name="aparnadevops.online"
hosted_zone_id="Z08890623TYW3LXK0JYNK"

for instance in $@
do
    echo "creating instance: $instance"


done