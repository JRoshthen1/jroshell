import fetch from "ags/fetch";
import Gio from "gi://Gio";

export type Role = "user" | "assistant" | "system";
export type Message = { role: Role; content: string };

export type LLMConfig = {
    baseUrl: string;
    apiKey?: string;
    model: string;
    systemPrompt?: string;
};

export const config: LLMConfig = {
    baseUrl: "http://localhost:11434",
    apiKey: "",
    model: "granite4.1:3b",
    systemPrompt: "You are a helpful assistant. Provide very short answers with emojis.",
};

export async function streamCompletion(
    messages: Message[],
    onChunk: (text: string) => void,
    onDone: () => void,
    onError: (err: string) => void,
) {
    try {
        const history: Message[] = config.systemPrompt
            ? [{ role: "system", content: config.systemPrompt }, ...messages]
            : messages;

        console.log("[LLM] POST", `${config.baseUrl}/api/chat`, { model: config.model, messageCount: history.length });

        const res = await fetch(`${config.baseUrl}/api/chat`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ model: config.model, messages: history, stream: true }),
        });

        if (!res.ok) {
            const errorText = await res.text();
            console.error("[LLM] HTTP Error", res.status, errorText);
            onError(`HTTP ${res.status}: ${errorText}`);
            return;
        }

        const stream = res.body as Gio.InputStream;
        const dis = new Gio.DataInputStream({ base_stream: stream, close_base_stream: true });
        const decoder = new TextDecoder(); // decodes Uint8Array → string

        while (true) {
            // read_line_async returns [Uint8Array | null, number]
            const [bytes, _len] = await new Promise<[Uint8Array | null, number]>((resolve, reject) => {
                dis.read_line_async(0, null, (src, result) => {
                    try {
                        resolve(src.read_line_finish(result));
                    } catch (e) {
                        reject(e);
                    }
                });
            });

            if (bytes === null) break; // stream ended

            const line = decoder.decode(bytes).trim(); // now line is a string
            if (!line) continue;
            
            console.log("[LLM] Line:", line); 

            try {
                const data = JSON.parse(line);
                const content = data?.message?.content;
                if (content) {
                    onChunk(content);
                }
                if (data.done) {
                    console.log("[LLM] Stream complete, reason:", data.done_reason);
                    onDone();
                    return;
                }
            } catch (e) {
                console.warn("[LLM] Skipping unparseable line:", line);
            }
        }

        onDone();
    } catch (e) {
        console.error("[LLM] Fatal error:", e);
        onError(String(e));
    }
}