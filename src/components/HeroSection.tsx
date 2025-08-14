import heroImage from "@/assets/beauty-hero.jpg";

const HeroSection = () => {
  return (
    <section className="relative h-[60vh] overflow-hidden">
      <div 
        className="absolute inset-0 bg-cover bg-center"
        style={{ backgroundImage: `url(${heroImage})` }}
      >
        <div className="absolute inset-0 bg-black/20"></div>
      </div>
      
      <div className="relative z-10 flex items-center justify-center h-full">
        <div className="text-center text-white max-w-4xl px-6">
          <h1 className="text-5xl md:text-7xl font-bold mb-6 tracking-tight">
            Asper Shop
          </h1>
          <p className="text-xl md:text-2xl mb-8 font-light opacity-95">
            Your Ultimate Beauty Destination
          </p>
          <p className="text-lg md:text-xl opacity-90 max-w-2xl mx-auto">
            Discover premium beauty products, skincare essentials, and luxury cosmetics 
            curated just for you
          </p>
        </div>
      </div>
    </section>
  );
};

export default HeroSection;