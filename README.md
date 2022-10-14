# SUMO for Docker

交通シミュレータ SUMO の実行環境．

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
    Bash-.Launch.->NS3<--ms-van3t-->SUMO
  end
```

## 想定動作環境

Dockerがインストールされたx86-64マシン

確認済
- WSLg (windows11 WSL2)
- Arch Linux

未確認
- XQuartz (macOS)
- VcXsrv (windows10)

## QUICK START

GUIアプリケーションを起動したい場合は，X11アプリができるように設定する．

### ビルドおよび起動

自分のユーザ名を指定する．
GUI アプリを X 転送するために必須．

```
docker build --build-arg USER=$USER - < Dockerfile -t docker-sumo
docker run -it --rm \
  --env="DISPLAY" \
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

[OSMWebWizard](https://sumo.dlr.de/docs/Tutorials/OSMWebWizard.html)の実行．Firefox が起動する．

```
python /sumo/tools/osmWebWizard.py
```

SUMO の実行．

```
sumo-gui osm.net.xml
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
  docker-sumo \
  bash
```

### OSMWebWizard Example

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

シミュレーションログはカレントディレクトリに生成される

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