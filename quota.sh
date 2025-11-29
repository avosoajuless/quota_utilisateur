#!/bin/bash

user=$(awk -F: '$3>=1000 && $3<=60000 {print $1}' /etc/passwd)
PARTITION="/home"

result=$(whereis quota)
if [ -n "$result" ];then
    echo -e "vous avez déjà la commande quota\n"
else
    echo -e "installation de la commande quota\n" 
    sudo apt install quota
fi

existence_partition=$(df -h | grep $PARTITION)
if [ -n "$existence_partition" ] ; then
    sudo sed -i "\|/home|s/defaults/defaults,usrquota,grpquota/" /etc/fstab
    sudo systemctl daemon-reload 
    sudo mount -o remount $PARTITION
    sudo checkquota -cug $PARTITION
    sudo quotaon $PARTITION
    for i in $user ;do
        sudo setquota -u $user 3000000 5000000 300 500 $PARTITION
    done
else
    echo -e "votre /home n'est pas une partition\n"
fi

for i in $user 
do
    blocks_used=$(sudo repquota $PARTITION | grep "$i" | awk '{print $3}')
    blocks_soft_limit=$(sudo repquota $PARTITION | grep "$i" | awk '{print $4}')
    blocks_hard_limit=$(sudo repquota $PARTITION | grep "$i" | awk '{print $5}')

    if [[ $blocks_used -gt $blocks_soft_limit ]]
    then
        echo -e "Avertissement :: vous avez dépasser la limite souple!!\n" | wall
    elif [[ $blocks_used -eq $blocks_hard_limit ]]
    then
        echo -e "Avertissement :: vous avez atteint la limite stricte!!\n" | wall
    fi

    inodes_used=$(sudo repquota $PARTITION/ | grep "$i" | awk '{print $7}')
    inodes_soft_limit=$(sudo repquota $PARTITION/ | grep "$i" | awk '{print $8}')
    inodes_hard_limit=$(sudo repquota $PARTITION/ | grep "$i" | awk '{print $9}')

    if [[ $inodes_used -gt $inodes_soft_limit ]]
    then
        echo -e "Avertissement :: vous avez dépasser la limite du nombre de fichier à créer!!\n" | wall
    elif [[ $inodes_used -eq $inodes_hard_limit ]]
    then
        echo -e "Avertissement :: vous avez atteint la limite du nombre de fichier que vous pouvez créer!!\n" | wall
    fi

done

PARTITION_DISK_EXT="/data"

existence_partition1=$(df -h | grep $PARTITION_DISK_EXT)
if [ -n "$existence_partition1" ] ; then
    sudo sed -i "\|/data|s/defaults/defaults,usrquota,grpquota/" /etc/fstab
    sudo systemctl daemon-reload 
    sudo mount -o remount $PARTITION_DISK_EXT
    sudo checkquota -cug $PARTITION_DISK_EXT
    sudo quotaon $PARTITION_DISK_EXT
    for i in $user ;do
        sudo setquota -u $user 3000000 5000000 300 500 $PARTITION_DISK_EXT
    done
else
    echo -e "votre /home n'est pas une partition\n"
fi

for i in $user 
do
    blocks_used_ext=$(sudo repquota $PARTITION_DISK_EXT | grep "$i" | awk '{print $3}')
    blocks_soft_limit_ext=$(sudo repquota $PARTITION_DISK_EXT | grep "$i" | awk '{print $4}')
    blocks_hard_limit_ext=$(sudo repquota $PARTITION_DISK_EXT | grep "$i" | awk '{print $5}')

    if [[ $blocks_used_ext -gt $blocks_soft_limit_ext ]]
    then
        echo -e "Avertissement :: vous avez dépasser la limite souple!!\n" | wall
    elif [[ $blocks_used_ext -eq $blocks_hard_limit_ext ]]
    then
        echo -e "Avertissement :: vous avez atteint la limite stricte!!\n" | wall
    fi

    inodes_used_ext=$(sudo repquota $PARTITION_DISK_EXT/ | grep "$i" | awk '{print $7}')
    inodes_soft_limit_ext=$(sudo repquota $PARTITION_DISK_EXT/ | grep "$i" | awk '{print $8}')
    inodes_hard_limit_ext=$(sudo repquota $PARTITION_DISK_EXT/ | grep "$i" | awk '{print $9}')

    if [[ $inodes_used_ext -gt $inodes_soft_limit_ext ]]
    then
        echo -e "Avertissement :: vous avez dépasser la limite du nombre de fichier à créer!!\n" | wall
    elif [[ $inodes_used_ext -eq $inodes_hard_limit_ext ]]
    then
        echo -e "Avertissement :: vous avez atteint la limite du nombre de fichier que vous pouvez créer!!\n" | wall
    fi

done

