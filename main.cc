#include <drogon/drogon.h>
int main() {
    //Set HTTP listener address and port
    drogon::app().addListener("0.0.0.0", 5555);
    //Load config file
    //drogon::app().loadConfigFile("../config.json");
    //drogon::app().loadConfigFile("../config.yaml");
    //Run HTTP framework,the method will block in the internal event loop
    drogon::app().registerHandler(
      "/health",
      [](const drogon::HttpRequestPtr &,
         std::function<void(const drogon::HttpResponsePtr &)> &&callback) {
          auto resp = drogon::HttpResponse::newHttpResponse(); // 200 por padrão
          resp->setBody("ok v2");
          callback(resp);
      },
      {drogon::Get});
    drogon::app().run();
    return 0;
}
