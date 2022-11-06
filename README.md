# ms-van3t for Docker

[ms-van3t](https://github.com/ms-van3t-devs/ms-van3t)のDockerコンテナ実行環境．

ネットワークシミュレータNS3と交通シミュレータSUMOを連携させたシミュレーションが可能．
Docker コンテナ内にシミュレータ実行環境を用意し，X Window System を通してホスト PC にアプリケーションを表示する．

```mermaid
flowchart TB
  subgraph Host
    subgraph Docker
        SUMO
        NS3
        Firefox[OSMWebWizard\non Firefox]
        Bash
    end
    
    Terminal-.docker run.->Bash
    Bash-.Launch.->Firefox<--/tmp/.X11-unix-->X[X Server]
    Bash-.Launch.->SUMO<--/tmp/.X11-unix-->X[X Server]
    Bash-.Launch.->NS3<--TraCI-->SUMO
  end
```

## 想定動作環境

Dockerがインストールされたx86-64マシン，必要に応じてX11環境．

確認済
- Windows11 WSLg
- Windows10 VcXsrv
- Arch Linux X11

未確認
- macOS XQuartz

## QUICK START


### ビルドおよび起動

自分のユーザ名を指定してビルドおよびコンテナを起動する．
GUIアプリケーションを起動したい場合は，ホストPCでX11アプリができるように設定する．

#### Docker

Dockerイメージをビルドおよびコンテナを起動するには以下のようにコマンド実行する．

```
docker build --build-arg USER=$USER - < Dockerfile -t ms-van3t
docker run -it --rm \
  --env="DISPLAY" \
  --volume="/etc/group:/etc/group:ro" \
  --volume="/etc/passwd:/etc/passwd:ro" \
  --volume="/etc/shadow:/etc/shadow:ro" \
  --volume="/etc/sudoers.d:/etc/sudoers.d:ro" \
  --volume="/tmp/.X11-unix:/tmp/.X11-unix:rw" \
  --user=$USER \
  ms-van3t \
  bash
```

実行結果を得たりソースコードを保持したい場合は必要に応じて任意のディレクトリをマウントする．

#### Docker Compose

Docker Composeを使う場合は以下のようにコマンドを実行する．

```
  docker compose build --build-arg="USER=$USER"
  docker compose up -d
```

sudoでdocker composeを実行する場合は `-E` オプションでユーザの環境変数を渡す．

```
  sudo -E docker compose up -d
```

`docker-compose.yml`内は必要に応じて編集する．
デフォルトでは，`scratch`，`sumo.conf.d`，`$HOME`をマウントする．


コンテナが起動したら，以下のように対話シェルを実行したり，直接必要なコマンドを実行する．

```
  docker compose exec --user $USER ms-van3t /bin/bash
  docker compose exec --user $USER --workdir /sumo/ms-van3t/ns-3.33/sumo.conf.d ms-van3t /sumo/tools/osmWebWizard.py
  docker compose exec --user $USER --workdir /sumo/ms-van3t/ns-3.33 ms-van3t ./waf --run "v2i-areaSpeedAdvisor-80211p"
```

### アプリケーションの実行例（コンテナ内）

[OSMWebWizard](https://sumo.dlr.de/docs/Tutorials/OSMWebWizard.html)の実行．Firefox が起動する．

```
python /sumo/tools/osmWebWizard.py
```

OSMWebWizardで作った実験ファイルを使ってSUMOを実行．

```
sumo-gui /path/to/osm.sumocfg
```

NS3で`scratch`ディレクトリにあるシミュレーションプログラムを実行する．

```
./waf --run "scratch-simulator"
```

## TUTORIAL

QUICKSTARTと同様にコンテナをビルド，起動する．

```
# ホストPC実行
docker run -it --rm \
  --env="DISPLAY" \
  --volume="/etc/group:/etc/group:ro" \
  --volume="/etc/passwd:/etc/passwd:ro" \
  --volume="/etc/shadow:/etc/shadow:ro" \
  --volume="/etc/sudoers.d:/etc/sudoers.d:ro" \
  --volume="/tmp/.X11-unix:/tmp/.X11-unix:rw" \
  --user=$USER \
  ms-van3t \
  bash
```

### OSMWebWizard example

OSMWebWizardを使って，交通シミュレーションの実験シナリオ（道路や信号の配置，自動車の移動情報）を生成する．
OSMWebWizardはウェブアプリとして提供されているため，コンテナ内のFirefoxを通して使う．
以下のpythonプログラムを実行するとブラウザが起動する．

```
# コンテナ内実行
python /sumo/tools/osmWebWizard.py
```

アプリケーション画面が開けたら，Positionの検索欄に「kashiwanoha」と入力してSearchボタンをクリックする．
柏の葉キャンパス付近の地図が表示されたらSelect Areaのチェックボタンをクリックし，実験エリアの範囲を選択する．

![](./doc/osmWebWizard.png)

設定を済ませたら，Generate Scenarioボタンをクリックする．
シナリオ生成が完了すると，自動的にSUMOシミュレータが起動する．

![](./doc/sumo.png)

地図が表示されるので，再生アイコンをクリックするとシミュレーションが開始される（地図を拡大してみると，車両等が移動しているのが確認できる）．
一定時間経過するとシミュレーションの終了を通知するダイアログが表示される．

### ms-van3t V2I example

SUMOとNS3を連携させたシミュレーションを実行する．
以下のディレクトリに移動し，サンプルプログラムを実行する．

```
cd /sumo/ms-van3t/ns-3.33
./waf --run "v2i-areaSpeedAdvisor-lte"
```

SUMOが起動し，車両の移動と通信がシミュレートされる．

![](./doc/v2i-areaSpeedAdvisor-lte.png)

# トラブルシューティング

## DNS解決ができない
docker build時にDNSの解決ができずにインターネット接続ができない場合は，
`--network host`オプションを付与してビルドする．

docker run時の場合は，
`--dns 8.8.8.8`オプションを付与してコンテナイメージを実行する．

## GUIアプリケーションが転送されない

権限周りが問題の場合はホストPCで以下のコマンドで許可する

```
xhost local:
```

終了時には通常状態に戻す．

```
xhost --local:
```
