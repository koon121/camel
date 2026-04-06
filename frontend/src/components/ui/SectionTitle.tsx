import { motion } from 'framer-motion';
import { useThemeStore } from '../../store/themeStore';

interface Props {
  title: string;
  subtitle?: string;
}

export default function SectionTitle({ title, subtitle }: Props) {
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true }}
      className="text-center mb-12"
    >
      <h2 className="text-heading font-black mb-3" style={{ color: 'var(--theme-text)' }}>{title}</h2>
      {subtitle && (
        <p className="text-base opacity-60 max-w-xl mx-auto" style={{ color: 'var(--theme-text)' }}>{subtitle}</p>
      )}
      <div className="flex items-center justify-center gap-3 mt-4">
        <div className="h-px w-16 opacity-30" style={{ background: accentColor }} />
        <div className="w-2 h-2 rounded-full" style={{ background: accentColor }} />
        <div className="h-px w-16 opacity-30" style={{ background: accentColor }} />
      </div>
    </motion.div>
  );
}
