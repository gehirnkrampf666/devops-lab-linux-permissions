#!/usr/bin/env bash
# fix.sh - puts every file and folder of /srv/clippy back to a safe state.
# Run it with:  sudo ./fix.sh        (you can run it as many times as you like)
#
# How to fill it in:
#   - Each block below is one row of the table in Round 2 of the lab.
#   - The first block (config/) is done for you as an example. Read it, then do the others the same way.
#   - Three commands are all you need:
#       chown OWNER:GROUP PATH     changes who owns it (the owner) and which group it belongs to
#       chmod MODE PATH            changes what owner, group and others may do (for example 750)
#       chmod -R / chown -R        the same, for a folder AND everything inside it (use with care)
#   - After each block, run  sudo ./fix.sh  and then  sudo ./verify.sh  to see which checks turned green.

set -euo pipefail   # stop at the first error, instead of carrying on and making things worse
B=/srv/clippy       # a short name for the folder, so the lines below stay readable

# --- Example (done for you): config/ holds the secrets -----------------------------
# Goal: the app (group clippy) can read the secrets, nobody else can, only root can change them.
chown root:clippy "$B/config" "$B/config/app.env"   # owner root, group clippy
chmod 750 "$B/config"                               # folder: root rwx, clippy r-x (can enter), others nothing
chmod 640 "$B/config/app.env"                       # file:   root rw-, clippy r-- (can read), others nothing

# --- 1. The top of the tree: /srv/clippy itself and deploy-error.log ------------------
# Goal: only root can change /srv/clippy. The error log belongs to root, group devs, and others cannot read it.


chown root:root "$B"
chmod 755 "$B"                                  
chown root:devs "$B/deploy-error.log"
chmod 640 "$B/deploy-error.log"                  

# --- 1. The top of the tree: /srv/clippy itself and deploy-error.log ------------------
chown root:root "$B"
chmod 755 "$B"                                   
chown root:devs "$B/deploy-error.log"
chmod 640 "$B/deploy-error.log"                  

# --- 2. app/ (the code) ---------------------------------------------------------------
chown -R root:root "$B/app"                      
find "$B/app" -type d -exec chmod 755 {} +       
find "$B/app" -type f -exec chmod 644 {} +       

# --- 3. logs/ -------------------------------------------------------------------------
chown clippy:devs "$B/logs"
chmod 2775 "$B/logs"                            
find "$B/logs" -mindepth 1 -type f -exec chown clippy:devs {} +
find "$B/logs" -mindepth 1 -type f -exec chmod 664 {} +

# --- 4. scripts/ and scripts/deploy.sh -------------------------------------------------
chown root:devs "$B/scripts" "$B/scripts/deploy.sh"
chmod 750 "$B/scripts"                           
chmod 750 "$B/scripts/deploy.sh"                 

# --- 5. keys/ and keys/deploy_key ------------------------------------------------------
chown deploy:deploy "$B/keys" "$B/keys/deploy_key"
chmod 700 "$B/keys"                              
chmod 600 "$B/keys/deploy_key"                   

# --- 6. data/ --------------------------------------------------------------------------
chown -R clippy:clippy "$B/data"
chmod 700 "$B/data"                              

# --- 7. backups/ and backups/dump ------------------------------------------------------
chown -R root:root "$B/backups"
chmod 755 "$B/backups"
chmod 755 "$B/backups/dump"                      # 755 statt 4755 -> setuid ist weg

echo "fix.sh finished. Now run: sudo ./verify.sh"