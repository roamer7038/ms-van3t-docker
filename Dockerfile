# usage: 
#
# docker build --build-arg USER=$USER - < Dockerfile -t ms-van3t
# docker run -it --rm \
#   --env="DISPLAY:$DISPLAY" \
#   --volume="/etc/group:/etc/group:ro" \
#   --volume="/etc/passwd:/etc/passwd:ro" \
#   --volume="/etc/shadow:/etc/shadow:ro" \
#   --volume="/etc/sudoers.d:/etc/sudoers.d:ro" \
#   --volume="/tmp/.X11-unix:/tmp/.X11-unix:rw" \
#   --user=$USER \
#   ms-van3t \
#   bash
#

FROM ubuntu:20.04

# SUMOのバージョン指定
# https://github.com/eclipse/sumo/tags
ENV SUMO_VERSION 1_12_0
ENV SUMO_HOME /sumo
# TIMEZONEを聞かれるのをスキップ
ENV DEBIAN_FRONTEND noninteractive
ENV TZ Asia/Tokyo
# GUI（Mesa）関連
ENV LIBGL_ALWAYS_SOFTWARE 1

# 必要なパッケージをインストール
RUN apt-get update && apt-get install -y \
  sudo \
  git \
  wget \
  make \
  cmake \
  python \
  nodejs \
  npm \
  g++ \
  libxerces-c-dev \
  libfox-1.6-dev \
  libgdal-dev \
  libproj-dev \
  libgl2ps-dev \
  swig \
  firefox && \
  apt-get clean && rm -rf /var/lib/apt/lists/*
# python /sumo/tools/osmWebWizard.py でFirefoxが起動する
# ms3-van3tの推奨IDEを導入する：libclang-common-8-dev qtcreater 

# SUMOのダウンロードおよび解凍
RUN wget https://github.com/eclipse/sumo/archive/refs/tags/v$SUMO_VERSION.tar.gz && \
  tar xzf v$SUMO_VERSION.tar.gz && \
  mv sumo-$SUMO_VERSION $SUMO_HOME && \
  rm v$SUMO_VERSION.tar.gz

# SUMOのビルド
WORKDIR $SUMO_HOME/
RUN mkdir -p build/cmake-build
WORKDIR $SUMO_HOME/build/cmake-build
RUN cmake ../.. && \
  make -j$(nproc)

WORKDIR $SUMO_HOME/
ENV PATH $PATH:$SUMO_HOME/bin

# ユーザを作成する
# --build-arg USER=$USER でユーザを指定
# SUMO_USERはコンテナ実行するユーザ名とホストPCのユーザ名を一致させる
ARG USER ubuntu
ENV SUMO_USER $USER
RUN adduser $SUMO_USER --disabled-password --gecos ""
RUN chown -R $SUMO_USER:$SUMO_USER $SUMO_HOME
# パスワード無しでsudo実行可能にする
RUN echo "$SUMO_USER ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers.d/$SUMO_USER
RUN chmod 0440 /etc/sudoers.d/$SUMO_USER

USER $SUMO_USER:$SUMO_USER
# ms-van3tをインストールする
RUN git clone https://github.com/marcomali/ms-van3t
WORKDIR $SUMO_HOME/ms-van3t
RUN yes '' | ./sandbox_builder.sh install-dependencies && \
  sudo apt-get clean && sudo rm -rf /var/lib/apt/lists/*
# NS3のビルド
WORKDIR $SUMO_HOME/ms-van3t/ns-3.33
# (add here what you want to enable)
RUN ./waf configure --build-profile=debug --enable-examples --enable-tests
RUN ./waf build

# for ms-van3t web-based vehicle visualizer
EXPOSE 8080
