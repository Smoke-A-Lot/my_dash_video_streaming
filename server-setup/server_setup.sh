# Step 1: Install ffmpeg
sudo apt update
sudo apt install ffmpeg -y
sudo apt install apache2 -y

# Step 2: Create directories
mkdir -p ~/dash-project/videos
mkdir -p ~/dash-project/transcoded/video1
mkdir -p ~/dash-project/transcoded/video2
mkdir -p ~/dash-project/dash-output/video1
mkdir -p ~/dash-project/dash-output/video2

# Step 3: Transcode Video 1
ffmpeg -i ~/dash-project/videos/video1.mp4 \
  -c:v libx264 -b:v 1500k -maxrate 1500k -bufsize 3000k \
  -vf "scale=1280:720" -c:a aac -b:a 128k \
  -y ~/dash-project/transcoded/video1/video1_1_5Mbps.mp4

ffmpeg -i ~/dash-project/videos/video1.mp4 \
  -c:v libx264 -b:v 2000k -maxrate 2000k -bufsize 4000k \
  -vf "scale=1280:720" -c:a aac -b:a 128k \
  -y ~/dash-project/transcoded/video1/video1_2Mbps.mp4

ffmpeg -i ~/dash-project/videos/video1.mp4 \
  -c:v libx264 -b:v 4000k -maxrate 4000k -bufsize 8000k \
  -vf "scale=1920:1080" -c:a aac -b:a 192k \
  -y ~/dash-project/transcoded/video1/video1_4Mbps.mp4

# Step 4: Create DASH manifest Video 1
ffmpeg \
  -i ~/dash-project/transcoded/video1/video1_1_5Mbps.mp4 \
  -i ~/dash-project/transcoded/video1/video1_2Mbps.mp4 \
  -i ~/dash-project/transcoded/video1/video1_4Mbps.mp4 \
  -f lavfi -i aevalsrc=0 \
  -map 0:v -map 1:v -map 2:v -map 3:a \
  -c:v copy -c:a aac -b:a 128k -shortest \
  -use_timeline 1 -use_template 1 -seg_duration 4 \
  -adaptation_sets "id=0,streams=v id=1,streams=a" \
  -f dash ~/dash-project/dash-output/video1/manifest.mpd

# Step 5: Copy to web server
sudo mkdir -p /var/www/html/dash/video1
sudo mkdir -p /var/www/html/dash/video2
sudo cp -r ~/dash-project/dash-output/video1/. /var/www/html/dash/video1/
sudo cp -r ~/dash-project/dash-output/video2/. /var/www/html/dash/video2/
sudo chmod -R 755 /var/www/html/dash/

echo "Server setup complete!"
echo "Video 1 URL: http://$(hostname -I | awk '{print $1}')/dash/video1/manifest.mpd"
echo "Video 2 URL: http://$(hostname -I | awk '{print $1}')/dash/video2/manifest.mpd"
