package mx.edu.tecdesoftware.market_backend.domain.service;

import com.fasterxml.jackson.databind.JsonNode;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.time.Duration;
import java.util.List;
import java.util.Map;

@Component
@ConditionalOnProperty(name = "assistant.provider", havingValue = "local")
class LocalModelClient implements CatalogLanguageModel {
    private final RestClient client;

    LocalModelClient(RestClient.Builder builder,
                     @Value("${assistant.local-url:http://127.0.0.1:8091}") String origin) {
        var factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(Duration.ofSeconds(3));
        factory.setReadTimeout(Duration.ofSeconds(30));
        client = builder.baseUrl(origin).requestFactory(factory).build();
    }

    @Override
    public String answer(String input) {
        try {
            JsonNode response = client.post().uri("/v1/chat/completions")
                    .body(Map.of("model", "ada5-gemma", "temperature", 0, "max_tokens", 240,
                            "messages", List.of(Map.of("role", "user", "content", INSTRUCTION + "\n" + input))))
                    .retrieve().body(JsonNode.class);
            String answer = response == null ? "" : response.at("/choices/0/message/content").asText("").strip();
            if (!answer.isEmpty()) return answer;
        } catch (RestClientException exception) {
            throw new AssistantUnavailableException("Local shopping assistant is unavailable");
        }
        throw new AssistantUnavailableException("Local shopping assistant returned an empty answer");
    }
}
