#!/bin/bash

echo -e "Content-Type: text/html\n\n"
echo "<!DOCTYPE html>"
echo "<html>"
echo "<head>"
echo "  <title>fichier.deb</title>"
echo "</head>"
echo "<body>"
echo "  <h1> Index of /fichier_deb </h1>"
echo "<ui>"
    for file in /var/www/html/fichier_deb/*.deb
    do
        name=$(basename "$file")
        echo "<li> <a href=\"/fichier_deb/$name\"download> $name </a> </li>"
    done
echo "</ui>"
echo "</body>"
echo "</html>"