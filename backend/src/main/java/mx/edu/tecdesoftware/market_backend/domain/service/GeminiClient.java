package mx.edu.tecdesoftware.market_backend.domain.service;

import com.fasterxml.jackson.databind.JsonNode;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.time.Duration;
import java.util.Map;

@Component
@ConditionalOnProperty(name = "assistant.provider", havingValue = "gemini", matchIfMissing = true)
public class GeminiClient implements CatalogLanguageModel {
    private final RestClient restClient;
    private final String apiKey;
    private final String model;

    public GeminiClient(RestClient.Builder builder,
                        @Value("${gemini.api-key:}") String apiKey,
                        @Value("${gemini.model:gemini-3.5-flash-lite}") String model,
                        @Value("${gemini.base-url:https://generativelanguage.googleapis.com}") String baseUrl) {
        SimpleClientHttpRequestFactory requestFactory = new SimpleClientHttpRequestFactory();
        requestFactory.setConnectTimeout(Duration.ofSeconds(5));
        requestFactory.setReadTimeout(Duration.ofSeconds(15));
        this.restClient = builder.baseUrl(baseUrl).requestFactory(requestFactory).build();
        this.apiKey = apiKey;
        this.model = model;
    }

    public String answer(String input) {
        if (apiKey == null || apiKey.isBlank()) {
            throw new AssistantUnavailableException("Shopping assistant is not configured");
        }
        try {
            JsonNode response = restClient.post()
                    .uri("/v1beta/interactions")
                    .header("x-goog-api-key", apiKey)
                    .body(Map.of(
                            "model", model,
                            "system_instruction", INSTRUCTION,
                            "input", input,
                            "store", false
                    ))
                    .retrieve()
                    .body(JsonNode.class);
            if (response == null || !"completed".equals(response.path("status").asText())) {
                throw new AssistantUnavailableException("Shopping assistant returned no completed answer");
            }
            for (JsonNode step : response.path("steps")) {
                if (!"model_output".equals(step.path("type").asText())) continue;
                StringBuilder answer = new StringBuilder();
                for (JsonNode part : step.path("content")) {
                    if ("text".equals(part.path("type").asText())) {
                        answer.append(part.path("text").asText());
                    }
                }
                if (!answer.isEmpty()) return answer.toString().trim();
            }
            throw new AssistantUnavailableException("Shopping assistant returned an empty answer");
        } catch (RestClientException exception) {
            throw new AssistantUnavailableException("Shopping assistant provider is unavailable");
        }
    }
}
