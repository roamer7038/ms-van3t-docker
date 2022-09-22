# SUMO for Docker

交通シミュレータSUMOの実行環境．

Dockerコンテナ内にシミュレータ実行環境を用意し，X Window Systemを通してホストPCにアプリケーションを表示する．

```mermaid
flowchart TB
  subgraph Host
    direction BT

    X[X Server]<--/tmp/.X11-unix-->SUMO
    X[X Server]<--/tmp/.X11-unix-->Firefox

    subgraph Docker
        SUMO
        Firefox
        Bash
    end

    Terminal-.->Bash
    Bash-.Launch.->SUMO
    Bash-.Launch.->Firefox
  end
```


## QUICK START

### X 転送の許可（ホストPC実行）

```
xhost local:
```

終了時には通常状態に戻す．

```
xhost --local:
```

### ビルドおよび起動

自分のユーザ名を指定する．
GUI アプリを X 転送するために必須．

```
docker build --build-arg USER=$USER - < Dockerfile -t docker-sumo
docker run -it --rm\
    --env="DISPLAY:$DISPLAY" \
    --volume="/etc/group:/etc/group:ro" \
    --volume="/etc/passwd:/etc/passwd:ro" \
    --volume="/etc/shadow:/etc/shadow:ro" \
    --volume="/etc/sudoers.d:/etc/sudoers.d:ro" \
    --volume="/tmp/.X11-unix:/tmp/.X11-unix:rw" \
    --user=$USER \
    docker-sumo \
    bash
```

実行結果の取得など，必要に応じて任意のディレクトリをマウントする．

### アプリケーションの実行（コンテナ内）

[OSMWebWizard](https://sumo.dlr.de/docs/Tutorials/OSMWebWizard.html)の実行．

```
python /sumo/tools/osmWebWizard.py
```

SUMOの実行．

```
sumo-gui osm.net.xml
```
