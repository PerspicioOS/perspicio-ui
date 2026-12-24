# Falha se o plugin distribuído contiver os ganchos de teste do PFileDialog
# (atrasos artificiais de leitura ou a variável de ambiente usada em versões anteriores).
if(NOT EXISTS "${PLUGIN}")
    message(FATAL_ERROR "plugin não encontrado: ${PLUGIN}")
endif()
file(STRINGS "${PLUGIN}" found REGEX "testReadDelayMs|testInspectDelayMs|PERSPICIO_UI_TEST")
if(found)
    message(FATAL_ERROR "ganchos de teste encontrados no módulo distribuído: ${found}")
endif()
message(STATUS "sem ganchos de teste em ${PLUGIN}")
