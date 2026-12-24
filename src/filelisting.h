// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
#pragma once

#include <QList>
#include <QString>
#include <atomic>
#include <functional>

// Leitura de pastas e locais para o PFileDialog. Só leitura: nada é aberto, executado ou
// alterado. Base: FileListing da PStore 0.1.4. Roda fora da linha da interface (veja
// PFileDialogModel), por isso não usa nada que dependa de QObject.
namespace Perspicio::FileListing {

struct Entry
{
    QString name;
    bool dir = false;
    bool hidden = false;     // nome começando com "."
    qint64 size = 0;
};

struct Folder
{
    bool readable = false;
    bool canceled = false;
    QList<Entry> entries;    // pastas primeiro, depois arquivos, em ordem natural
};

// Lê uma pasta. isCanceled é consultada durante a leitura para parar cedo quando o usuário já
// foi para outra pasta. Arquivos especiais (dispositivos, sockets) e links quebrados ficam de fora.
Folder read(const QString &folder, const std::function<bool()> &isCanceled = {});

struct Place
{
    QString name, path;
    QString kind;            // home, downloads, root, device
};
// Pasta pessoal, Downloads (se existir), sistema de arquivos e dispositivos externos montados
QList<Place> places(const QString &home, const QString &downloads);
// Ponto de montagem de um dispositivo externo (pendrive, HD, cartão)
bool isExternalMount(const QString &mountPoint, const QString &device);

// Ordem natural ("Foto 2" antes de "Foto 10"), sem diferenciar maiúsculas
void sortNatural(QList<Entry> &entries);

// Existe algo com esse caminho, e é uma pasta? Faz uma consulta ao disco (pode demorar num
// dispositivo lento), por isso o PFileDialogModel a chama fora da linha da interface.
struct PathInfo
{
    bool exists = false;     // inclui links quebrados: também seriam substituídos
    bool dir = false;
};
PathInfo inspect(const QString &path);

#ifdef PERSPICIO_UI_TEST_HOOKS
// Só nas compilações de teste (tests/tst_filedialog): atraso artificial em cada leitura de
// pasta e em cada consulta de caminho, para simular um disco lento. Não existe no módulo
// distribuído.
extern std::atomic<int> testReadDelayMs;
extern std::atomic<int> testInspectDelayMs;
#endif

} // namespace Perspicio::FileListing
