#!/bin/bash
yum update -y
yum install -y httpd

# Start httpd and enable on boot
systemctl start httpd
systemctl enable httpd

# Fetch instance metadata (IMDSv2)
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)
REGION=$(echo "$AZ" | sed 's/[a-z]$//')
DNS=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-hostname)
LAUNCH_TIME=$(date '+%Y-%m-%d %H:%M:%S %Z')

# If public hostname is empty, fall back to private
if [ -z "$DNS" ]; then
    DNS=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-hostname)
fi

# Write the index.html
cat <<'HTMLEOF' > /var/www/html/index.html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AWS Instance Info</title>
    <link rel="stylesheet" href="https://www.w3schools.com/w3css/4/w3.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        body { background-color: #f1f1f1; }
        .info-card { margin-bottom: 16px; }
        .icon { width: 40px; text-align: center; }
    </style>
</head>
<body>

<div class="w3-container w3-center w3-padding-32">
    <h1 class="w3-text-dark-grey"><i class="fa-brands fa-aws"></i> AWS Instance Info</h1>
</div>

<div class="w3-content" style="max-width: 700px;">

    <div class="w3-card w3-white w3-round info-card">
        <div class="w3-container w3-padding">
            <div class="w3-row">
                <div class="icon w3-col"><i class="fa-regular fa-clock w3-text-blue w3-xlarge"></i></div>
                <div class="w3-rest">
                    <h4 class="w3-text-grey">Current Date &amp; Time</h4>
                    <p class="w3-large" id="datetime">PLACEHOLDER_DATETIME</p>
                </div>
            </div>
        </div>
    </div>

    <div class="w3-card w3-white w3-round info-card">
        <div class="w3-container w3-padding">
            <div class="w3-row">
                <div class="icon w3-col"><i class="fa-solid fa-location-dot w3-text-green w3-xlarge"></i></div>
                <div class="w3-rest">
                    <h4 class="w3-text-grey">Availability Zone</h4>
                    <p class="w3-large">PLACEHOLDER_AZ</p>
                </div>
            </div>
        </div>
    </div>

    <div class="w3-card w3-white w3-round info-card">
        <div class="w3-container w3-padding">
            <div class="w3-row">
                <div class="icon w3-col"><i class="fa-solid fa-globe w3-text-orange w3-xlarge"></i></div>
                <div class="w3-rest">
                    <h4 class="w3-text-grey">DNS Details</h4>
                    <p class="w3-large">PLACEHOLDER_DNS</p>
                </div>
            </div>
        </div>
    </div>

    <div class="w3-card w3-white w3-round info-card">
        <div class="w3-container w3-padding">
            <div class="w3-row">
                <div class="icon w3-col"><i class="fa-solid fa-map w3-text-red w3-xlarge"></i></div>
                <div class="w3-rest">
                    <h4 class="w3-text-grey">AWS Region</h4>
                    <p class="w3-large">PLACEHOLDER_REGION</p>
                </div>
            </div>
        </div>
    </div>

    <div class="w3-card w3-white w3-round info-card">
        <div class="w3-container w3-padding">
            <div class="w3-row">
                <div class="icon w3-col"><i class="fa-solid fa-arrow-up w3-text-purple w3-xlarge"></i></div>
                <div class="w3-rest">
                    <h4 class="w3-text-grey">Site Up Since</h4>
                    <p class="w3-large">PLACEHOLDER_UPTIME</p>
                </div>
            </div>
        </div>
    </div>

</div>

<footer class="w3-container w3-center w3-padding-16 w3-text-grey">
    <p>Served from an EC2 instance via Apache httpd</p>
</footer>

<script>
    function updateClock() {
        document.getElementById('datetime').textContent = new Date().toLocaleString();
    }
    updateClock();
    setInterval(updateClock, 1000);
</script>

</body>
</html>
HTMLEOF

# Replace placeholders with actual values
sed -i "s|PLACEHOLDER_AZ|$AZ|g" /var/www/html/index.html
sed -i "s|PLACEHOLDER_REGION|$REGION|g" /var/www/html/index.html
sed -i "s|PLACEHOLDER_DNS|$DNS|g" /var/www/html/index.html
sed -i "s|PLACEHOLDER_UPTIME|$LAUNCH_TIME|g" /var/www/html/index.html
