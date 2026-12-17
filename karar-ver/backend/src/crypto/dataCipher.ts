import { createCipheriv, createDecipheriv, randomBytes } from "node:crypto";

export interface EncryptedBlob {
  keyId: string;
  iv: Buffer;
  ciphertext: Buffer;
  tag: Buffer;
}

/** AES-256-GCM envelope for sync payloads; keys are addressed by id so they can be rotated. */
export class DataCipher {
  constructor(
    private readonly keys: Map<string, Buffer>,
    private readonly activeKeyId: string,
  ) {
    if (!keys.has(activeKeyId)) throw new Error("active data key missing");
  }

  get activeKey(): string {
    return this.activeKeyId;
  }

  static aad(userId: string, collection: string, id: string, version: number): Buffer {
    return Buffer.from(`${userId}|${collection}|${id}|${version}`, "utf8");
  }

  encrypt(plaintext: Buffer, aad: Buffer): EncryptedBlob {
    const key = this.keys.get(this.activeKeyId)!;
    const iv = randomBytes(12);
    const cipher = createCipheriv("aes-256-gcm", key, iv);
    cipher.setAAD(aad);
    const ciphertext = Buffer.concat([cipher.update(plaintext), cipher.final()]);
    return { keyId: this.activeKeyId, iv, ciphertext, tag: cipher.getAuthTag() };
  }

  decrypt(blob: EncryptedBlob, aad: Buffer): Buffer {
    const key = this.keys.get(blob.keyId);
    if (!key) throw new Error(`unknown data key id ${blob.keyId}`);
    const decipher = createDecipheriv("aes-256-gcm", key, blob.iv);
    decipher.setAAD(aad);
    decipher.setAuthTag(blob.tag);
    return Buffer.concat([decipher.update(blob.ciphertext), decipher.final()]);
  }
}
