OUT_DIR="dist"
mkdir -p $OUT_DIR

id=$(docker create $IMAGE_NAME)
docker cp $id:/usr/local/bin/snapclient $OUT_DIR/snapclient
docker cp $id:/usr/local/bin/snapserver $OUT_DIR/snapserver
docker cp $id:/usr/local/bin/snapserver.conf $OUT_DIR/snapserver.conf
docker cp $id:/usr/share/snapserver/snapweb $OUT_DIR/snapweb
docker rm $id

ls -lh dist
file $OUT_DIR/snapserver
