# usage: 
#
# docker build --build-arg USER=$USER - < Dockerfile -t docker-sumo
# docker run -it --rm\
#   --env="DISPLAY:$DISPLAY" \
#   --volume="/etc/group:/etc/group:ro" \
#   --volume="/etc/passwd:/etc/passwd:ro" \
#   --volume="/etc/shadow:/etc/shadow:ro" \
#   --volume="/etc/sudoers.d:/etc/sudoers.d:ro" \
#   --volume="/tmp/.X11-unix:/tmp/.X11-unix:rw" \
#   --user=$USER \
#   docker-sumo \
#   bash
#

FROM ubuntu:20.04

# SUMOのバージョン指定
ENV SUMO_VERSION 1.12.0
ENV SUMO_HOME /sumo
# TIMEZONEを聞かれるのをスキップ
ENV DEBIAN_FRONTEND noninteractive
ENV TZ Asia/Tokyo
# GUI（Mesa）関連
ENV LIBGL_ALWAYS_SOFTWARE 1

# SUMOの依存関連
RUN apt update && apt install -y \
  wget \
  make \
  cmake \
  python \
  g++ \
  libxerces-c-dev \
  libfox-1.6-dev \
  libgdal-dev \
  libproj-dev \
  libgl2ps-dev \
  swig \
  firefox # python /sumo/tools/osmWebWizard.py で起動する用のブラウザ

# SUMOのダウンロードおよび解凍
RUN wget http://downloads.sourceforge.net/project/sumo/sumo/version%20$SUMO_VERSION/sumo-src-$SUMO_VERSION.tar.gz
RUN tar xzf sumo-src-$SUMO_VERSION.tar.gz && \
  mv sumo-$SUMO_VERSION $SUMO_HOME && \
  rm sumo-src-$SUMO_VERSION.tar.gz

# SUMOのビルド
WORKDIR $SUMO_HOME/
RUN mkdir -p build/cmake-build
WORKDIR $SUMO_HOME/build/cmake-build
RUN cmake ../..
RUN make -j$(nproc)

WORKDIR $SUMO_HOME/
ENV PATH $PATH:$SUMO_HOME/bin

# --build-arg USER=$USER でユーザを指定
# SUMO_USERはコンテナ実行するユーザ名とホストPCのユーザ名を一致させる
ARG USER ubuntu
ENV SUMO_USER $USER
RUN adduser $SUMO_USER --disabled-password
RUN chown -R $SUMO_USER:$SUMO_USER $SUMO_HOME
# CMD sumo-gui
