import multipart from "@fastify/multipart";

export const registerMultipart = (fastify) => () => {
  fastify.register(multipart);
};

export const isMultipart = (req) => () => {
  return req.isMultipart && req.isMultipart();
};

export const parseMultipartImpl = (req) => () => {
  return new Promise(async (resolve, reject) => {
    try {
      const parts = {};
      const files = {};
      for await (const part of req.parts()) {
        if (part.type === "file") {
          const buf = await part.toBuffer();
          files[part.fieldname] = {
            filename: part.filename,
            mimetype: part.mimetype,
            encoding: part.encoding,
            buffer: buf,
          };
        } else {
          parts[part.fieldname] = part.value;
        }
      }
      resolve({ parts, files });
    } catch (e) {
      reject(e);
    }
  });
};
