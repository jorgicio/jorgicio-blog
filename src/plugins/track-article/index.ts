import type { Core } from '@strapi/strapi';

export default {
  register({ strapi }) {
    strapi.documents.use(async(context, next) => {
      if (context.uid === 'api::article.article' && context.action === 'create') {
        const latest = await strapi.documents('api::article.article').findMany({
          sort: { articleId: 'desc' },
          limit: 1
        });

        const nextId = (latest[0]?.articleId || 0) + 1;
        context.params.data.articleId = nextId;
      }
      return next();
    });
  },

  bootstrap() {}
};
