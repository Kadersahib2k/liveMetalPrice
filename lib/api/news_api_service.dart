import '../models/news_article.dart';
import 'news_translations.dart';

/// Abstract API Service contract for news retrieval.
abstract class NewsApiService {
  /// Fetches the current list of news articles.
  Future<List<NewsArticle>> fetchNewsArticles(String language);

  /// Simulates fetching a new real-time breaking news article.
  Future<NewsArticle> fetchLatestBreakingNews(String language);
}

/// Concrete implementation of [NewsApiService] providing simulated high-fidelity news.
class NewsApiServiceImpl implements NewsApiService {
  int _poolIndex = 0;

  // Static list of premium initial Indian market news articles (English baseline)
  // Structured into categories (12 per category) to ensure we can select 10 per category on refresh.
  final List<NewsArticle> _allArticlesPool = [
    // --- COMMODITIES (12 articles) ---
    NewsArticle(
      id: 'comm_1',
      title: 'Gold Prices Surge in Chennai and Mumbai Markets Amid Festive Demand',
      summary: 'Retail gold prices in major Indian metros witnessed a sharp spike today due to robust buying interest ahead of the wedding season.',
      content: 'Gold rates in India jumped today, tracking strong global cues and a significant surge in domestic retail demand. In Chennai, 22-carat gold crossed new milestones, prompting consumers to lock in purchases early. Local jewelers anticipate sales to grow by 15% year-on-year, despite higher prices. Analysts suggest that the ongoing geo-political tensions and expectations of central bank policy rate cuts globally are keeping gold prices elevated.',
      source: 'Economic Times India',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
      isTrending: true,
    ),
    NewsArticle(
      id: 'comm_2',
      title: 'MCX Silver Hits Record Highs as Industrial Demand Peaks in Solar Sector',
      summary: 'Silver futures on the Multi Commodity Exchange (MCX) rallied sharply, driven by intense industrial consumption in green tech applications.',
      content: 'Silver prices soared to a lifetime high on the Multi Commodity Exchange (MCX) today as demand for the white metal continued to outstrip supply. Industrial demand has seen a significant boost in India, particularly from the solar photovoltaic panel manufacturing and electric vehicle electronics sectors. Unlike gold, which is primarily seen as a store of value, silver is benefiting from its dual role as a precious and highly industrial metal.',
      source: 'Business Standard',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
      isTrending: true,
    ),
    NewsArticle(
      id: 'comm_3',
      title: 'Sovereign Gold Bonds (SGB) Series IV Subscription Opens Today across India',
      summary: 'The Reserve Bank of India has opened the next tranche of Sovereign Gold Bonds with an issue price of ₹6,200 per gram.',
      content: 'The RBI has opened subscription for the latest series of Sovereign Gold Bonds (SGB). The issue price has been fixed at ₹6,200 per gram of gold, with a ₹50 discount for online applicants. SGBs offer an annual interest rate of 2.5% on the initial investment amount, paid semi-annually, and the capital gains upon maturity are tax-exempt, making it the most attractive investment vehicle for retail investors.',
      source: 'NDTV Profit',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'comm_4',
      title: 'Import Duty Cut on Gold and Silver: What it Means for Jewelers in Mumbai',
      summary: 'Government has slashed basic customs duty on gold and silver to support legitimate bullion trades and reduce smuggling.',
      content: 'In a significant boost to the jewelry sector, the Government of India has reduced the basic customs duty on gold and silver to 6%. The decision, aimed at curbing smuggling and boosting legitimate bullion trades, was hailed by the India Bullion and Jewellers Association (IBJA). Retail prices are expected to drop immediately in the local markets, leading to a potential spike in demand.',
      source: 'Press Trust of India (PTI)',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
    ),
    NewsArticle(
      id: 'comm_5',
      title: 'Gold Demand Spikes in South India Markets Led by Wedding season buying',
      summary: 'Jewelers across Tamil Nadu and Kerala report heavy footfall as families rush to buy gold for weddings.',
      content: 'Retail jewelry outlets in Chennai, Coimbatore, and Kochi are witnessing massive traffic today as gold continues to be the preferred bridal asset. Families are choosing physical jewelry and gold coins as secure heirloom assets. Local jewelers have introduced zero-wastage promotion schemes to maintain competitive volumes.',
      source: 'The Hindu BusinessLine',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '4 min read',
    ),
    NewsArticle(
      id: 'comm_6',
      title: 'Global Copper Deficit Squeezes MCX Futures Past ₹780 Per Kg',
      summary: 'Copper prices surged to a 6-month high as South American mine closures choke refined copper supplies.',
      content: 'Copper prices on the MCX jumped 3.5% in early trading today, hitting a six-month high. The surge is attributed to severe supply disruptions at major mines in Chile and Peru, coupled with expanding manufacturing PMI indices in India and China. Indian electrical machinery manufacturers are expressing concerns over rising raw material costs.',
      source: 'Reuters India',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'comm_7',
      title: 'Aluminum Prices Rise on Supply Chain Obstacles and High Power Tariffs',
      summary: 'Smelters reduce production as coal shortages hit power-intensive aluminum manufacturing units.',
      content: 'Aluminum prices rose by 1.8% on the commodity exchange as industrial buyers scrambled to cover short positions. Shortages of domestic coal forced independent power plants in India to pay premium rates for imported fuel, increasing the cost of production for major non-ferrous aluminum producers.',
      source: 'LiveMint',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'comm_8',
      title: 'Zinc Market Recovers as European Smelters Cut Output Amid Energy Crunch',
      summary: 'MCX Zinc futures gain 2.4% following global output reductions and improved domestic automotive demand.',
      content: 'Zinc prices rallied today as major European smelting units declared production slowdowns. In the domestic Indian market, rising commercial vehicle production has boosted zinc consumption for sheet metal galvanization, leading local brokerages to upgrade short-term price targets.',
      source: 'Financial Express',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
    ),
    NewsArticle(
      id: 'comm_9',
      title: 'Platinum Industrial Demand Surges in Indian Automotive Catalytic Converter sector',
      summary: 'Indian emissions standards drive higher platinum consumption in diesel commercial vehicle exhausts.',
      content: 'Platinum futures on the MCX saw positive trading volumes as manufacturers increased procurements for auto-catalysts. Rigorous BS-VI emission norms in India demand higher concentration of platinum-group metals, insulating local prices from global luxury jewelry demand slowdowns.',
      source: 'Economic Times',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'comm_10',
      title: 'India Bullion Association Announces Price Caps to Stabilize Volatile Markets',
      summary: 'Association coordinates with local bullion dealers to prevent speculative price spikes.',
      content: 'The India Bullion and Jewellers Association (IBJA) has issued guidance to member jewellers to adopt strict transparency measures. The advisory aims to eliminate unofficial premiums charged by retail dealers during high festive periods, protecting retail consumers from speculative bubbles.',
      source: 'Press Trust of India (PTI)',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
    ),
    NewsArticle(
      id: 'comm_11',
      title: 'Steel Scrap Recycling Units Gain Tax Relief under New Circular',
      summary: 'GST department issues clarifications easing tax compliance on scrap metal transactions.',
      content: 'Metal recycling units in Chennai and Mumbai have welcomed a new regulatory circular offering simplified compliance procedures for secondary steel processing. The policy reduces reverse charge liabilities, incentivizing organized scrap collection centers.',
      source: 'Business Standard',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'comm_12',
      title: 'Crude Oil Price Fluctuation Hits Indian Commodity Indexes and Metal Transit Costs',
      summary: 'Volatility in Brent Crude impacts freight rates for bulk metal imports and smelting transport logistics.',
      content: 'Fluctuating crude oil prices have created ripple effects in non-ferrous metal logistics. With freight rates rising by 8% over the past month, the import costs of alumina and copper concentrates have pushed spot prices higher in local warehouse hubs.',
      source: 'Bloomberg India',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '4 min read',
    ),

    // --- MARKETS (12 articles) ---
    NewsArticle(
      id: 'mark_1',
      title: 'BSE Sensex Gains 600 Points Powered by Steel and Metal Stocks Rally',
      summary: 'Indian benchmark indices closed higher as metal companies led the gains following reports of potential anti-dumping duties.',
      content: 'The Indian stock markets witnessed a broad-based rally today, with the BSE Sensex closing over 600 points higher at 79,800. The Nifty Metal index was the top performer, gaining nearly 2.8%. Shares of major steelmakers saw heavy volume buying after speculation arose that the Ministry of Finance might impose stricter import duties on cheap steel imports.',
      source: 'LiveMint',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
      isTrending: true,
    ),
    NewsArticle(
      id: 'mark_2',
      title: 'Nifty Metal Index Outperforms Benchmarks as Global Copper Prices Rally',
      summary: 'Index surges 3.2% with Hindalco, Tata Steel, and JSW Steel leading the pack on high volumes.',
      content: 'The Nifty Metal sectoral index surged today, outperforming the benchmark Nifty 50. Strong global demand for copper and base metals, combined with local industrial infrastructure spending, drove institutional investors to increase exposure to metal equities.',
      source: 'CNBC-TV18',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
      isTrending: true,
    ),
    NewsArticle(
      id: 'mark_3',
      title: 'Tata Steel Shares Up on Import Tariff Reports and Domestic Volume Growth',
      summary: 'Stock climbs 4.5% as investors expect trade barriers on Chinese cheap imports to boost profits.',
      content: 'Tata Steel shares witnessed high-volume purchasing today. The market expects the central government to impose anti-dumping duties on hot-rolled coils, protecting domestic steel mills from predatory pricing by overseas competitors.',
      source: 'NDTV Profit',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'mark_4',
      title: 'Hindalco Share Price Surges as US Subsidiary Novelis Reports Strong Earnings',
      summary: 'Aluminum giant gains 5% following positive earnings guidance and strong industrial orders.',
      content: 'Hindalco Industries saw its shares touch a new multi-week high today. Strong performance by Novelis, its global aluminum recycling arm, coupled with steady demand in India for packaging and EV components, contributed to positive investor sentiments.',
      source: 'Bloomberg India',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'mark_5',
      title: 'Commodity Trading Volumes Peak on MCX Driven by Gold and Crude Volatility',
      summary: 'Exchange reports record daily turnover as retail and institutional participations expand.',
      content: 'The Multi Commodity Exchange of India (MCX) reported a 22% increase in active trading client accounts this quarter. Intense price actions in gold contracts and energy markets have attracted short-term traders seeking hedging options.',
      source: 'Financial Express',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
    ),
    NewsArticle(
      id: 'mark_6',
      title: 'JSW Steel Plans Major Capacity Expansion at Karnataka Smelting Plant',
      summary: 'Company targets 5 million tons extra annual production to meet infrastructure demands.',
      content: 'JSW Steel has announced a capital expenditure plan to expand its smelting facility in Karnataka. The expansion targets high-grade structural steel production, feeding into central highway and railway construction projects.',
      source: 'Business Standard',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'mark_7',
      title: 'BSE Metal Index Leads Sectoral Gains as Global Commodities Rebound',
      summary: 'Institutional buying returns to metal stocks as commodity prices show signs of recovery.',
      content: 'The BSE Metal Index was the star performer on Dalal Street today. Large foreign institutional investors turned net buyers in heavyweights like Vedanta, Tata Steel, and Hindalco, signaling a cyclical rotation back into commodities.',
      source: 'Economic Times',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'mark_8',
      title: 'Vedanta Dividend Announcement Sparks Heavy Buying in Early Stock Trading',
      summary: 'Board approves interim dividend of ₹11 per share, boosting retail trading volumes.',
      content: 'Shares of Vedanta Limited opened gap-up today after the board declared a generous interim dividend. Retail investors flooded the exchange, driving trading volumes to three times the daily average and lifting the stock price by 4%.',
      source: 'LiveMint',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
    ),
    NewsArticle(
      id: 'mark_9',
      title: 'Nifty Reclaims 24,000 Level Guided by Global Cues and Metal Recoveries',
      summary: 'Market bounces back from morning losses as metal and banking stocks stage late recovery.',
      content: 'The NSE Nifty 50 index rebounded dramatically in the final hour of trading, reclaiming the psychological 24,000 level. Strong afternoon sessions in European markets and local short-covering in metal stock indices drove the positive closure.',
      source: 'NDTV Profit',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'mark_10',
      title: 'Steel Authority of India (SAIL) Reports Substantial Profit Growth in Q1',
      summary: 'Public sector undertaking beats consensus estimates on improved capacity utilization.',
      content: 'SAIL declared its financial results for the first quarter, reporting a 15% increase in net profit. Improved capacity utilization and lower coking coal import costs helped offset lower global steel prices, pleasing institutional investors.',
      source: 'Business Standard',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
    ),
    NewsArticle(
      id: 'mark_11',
      title: 'National Aluminium Company (NALCO) Shares Surge on Export Volume Rise',
      summary: 'Bauxite export orders from Southeast Asia push NALCO stock price up by 6.2%.',
      content: 'NALCO shares were in high demand today. The state-run aluminum producer secured new bulk alumina export contracts, driving optimistic revenue forecasts for the second half of the fiscal year.',
      source: 'CNBC-TV18',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'mark_12',
      title: 'Midcap Metal Stocks Outperform Bluechips as Domestic Demands Accelerate',
      summary: 'Secondary steel producers and specialty alloy makers see stocks hit new high levels.',
      content: 'Specialty metal makers and alloy manufacturers saw heavy buying today. Unlike major steelmakers exposed to global exports, midcap alloy producers benefit directly from domestic industrial demands in defense and aerospace sectors.',
      source: 'Financial Express',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),

    // --- ECONOMY (12 articles) ---
    NewsArticle(
      id: 'econ_1',
      title: 'RBI Keeps Repo Rate Unchanged at 6.5%, Focuses on Balancing Inflation',
      summary: 'The Reserve Bank of India Monetary Policy Committee decided to maintain the policy rate, aiming to bring retail inflation down to the 4% target.',
      content: 'The RBI Monetary Policy Committee (MPC), headed by Governor Shaktikanta Das, announced its decision to keep the policy repo rate unchanged at 6.5% for the eighth consecutive time. The decision aligns with market consensus as the central bank remains vigilant about food inflation risks while supporting robust GDP growth projections.',
      source: 'NDTV Profit',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '4 min read',
      isTrending: false,
    ),
    NewsArticle(
      id: 'econ_2',
      title: 'India GDP Growth Projected at 7.2% for Current Fiscal Year by Central Bank',
      summary: 'Strong domestic demand, manufacturing sector expansions, and government capex keep growth on track.',
      content: 'The Reserve Bank of India has maintained its GDP growth projection for the current financial year at 7.2%. The central bank cited strong domestic consumption, recovery in rural demand, and sustained government infrastructure expenditure as key drivers.',
      source: 'Bloomberg India',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
      isTrending: true,
    ),
    NewsArticle(
      id: 'econ_3',
      title: 'India Retail Inflation Eases to 4.3% in Latest Monthly Economic Print',
      summary: 'CPI inflation declines close to Central Bank target as core inflation indices drop.',
      content: 'India\'s retail inflation, measured by the Consumer Price Index (CPI), cooled down to 4.3% in the latest monthly survey. A reduction in core inflation components and soft fuel prices helped offset persistent volatility in food prices, providing relief to households.',
      source: 'Economic Times',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'econ_4',
      title: 'Rupee Gains Strength Against US Dollar Amid Strong Foreign Capital Inflows',
      summary: 'The Indian Rupee appreciated by 12 paise to close at 83.34 against the dollar, supported by consistent FII buying in local debt markets.',
      content: 'The Indian Rupee edged higher against the US Dollar today as foreign institutional investors (FIIs) continued to buy Indian government bonds, especially after India\'s inclusion in global emerging market indices. Forex traders noted that the Reserve Bank of India actively managed the volatility.',
      source: 'Bloomberg India',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'econ_5',
      title: 'India Manufacturing PMI Expands to 58.4 in Latest Monthly Print',
      summary: 'S&P Global India Manufacturing Purchasing Managers\' Index indicates the strongest expansion in factory activity this year.',
      content: 'India\'s manufacturing sector growth gained further momentum today, with the PMI rising to 58.4. This indicates a robust expansion in factory output and new orders. Companies reported aggressive hiring and increased raw material purchasing to meet sustained domestic and international demand.',
      source: 'CNBC-TV18',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
      isTrending: true,
    ),
    NewsArticle(
      id: 'econ_6',
      title: 'Foreign Portfolio Investors Pump Funds into Indian Debt and Sovereign Bonds',
      summary: 'India JP Morgan emerging market bond index inclusion sparks massive inflows.',
      content: 'Indian sovereign debt instruments recorded significant inflows this month as international fund managers adjusted their portfolios following India\'s inclusion in the emerging market index. The inflow has helped support the rupee and keep bond yields stable.',
      source: 'LiveMint',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'econ_7',
      title: 'Forex Reserves Touch New Record High of \$650 Billion, Reports RBI',
      summary: 'Reserves expand on currency assets growth and active Reserve Bank interventions.',
      content: 'India\'s foreign exchange reserves increased by \$4.2 billion to hit an all-time high of \$650 billion, providing a solid buffer against potential external macroeconomic shocks and global currency market volatility.',
      source: 'Reuters India',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
    ),
    NewsArticle(
      id: 'econ_8',
      title: 'Industrial Production Growth Accelerates to 5.6% Driven by Mining Sector',
      summary: 'Factory output climbs as mining operations and metal processing show sharp expansions.',
      content: 'India\'s Index of Industrial Production (IIP) grew by 5.6% in the latest data release. Capital goods manufacturing and mining activities showed the strongest performances, indicating healthy industrial demand and capital expansion across firms.',
      source: 'Business Standard',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'econ_9',
      title: 'Fiscal Deficit Narrows as Direct and Indirect Tax Collections Beat Estimates',
      summary: 'Finance Ministry reports robust tax collection growth, keeping fiscal targets on track.',
      content: 'The central government\'s fiscal deficit narrowed in the first half of the fiscal year. Strong collections of GST and corporate taxes have helped offset higher infrastructure expenditures, allowing the government to maintain its fiscal path.',
      source: 'Financial Express',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'econ_10',
      title: 'IMF Upgrades India GDP Growth Forecast to 7.0% Citing Strong Domestic Demand',
      summary: 'International Monetary Fund highlights India as the fastest-growing major economy globally.',
      content: 'The International Monetary Fund (IMF) has revised its GDP growth forecast for India up to 7.0%. The organization cited resilient private consumption and robust public investments in infrastructure as the primary reasons for the upgrade.',
      source: 'CNBC-TV18',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'econ_11',
      title: 'Export Growth Led by Engineering Goods and Metal Products in Q2 Survey',
      summary: 'Trade data shows expansion in refined non-ferrous products and machinery shipments.',
      content: 'India\'s merchandise exports recorded a 6% growth in the second quarter, led by engineering goods, aluminum fabrications, and steel products. Emerging markets in the Middle East and Africa continue to be major destinations for local manufactures.',
      source: 'The Hindu BusinessLine',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'econ_12',
      title: 'Indian Services Sector Remains Resilient, PMI Stands at 60.2 in Survey',
      summary: 'Services output continues robust growth on strong domestic demands and new business orders.',
      content: 'The S&P Global India Services PMI showed another month of rapid expansion, coming in at 60.2. New orders and international business demand for digital services and financial consulting remained the primary growth drivers.',
      source: 'Economic Times',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
    ),

    // --- GENERAL (12 articles) ---
    NewsArticle(
      id: 'gene_1',
      title: 'GST Council Proposes Flat Tax Slab Rationalization for Non-Ferrous Metals',
      summary: 'In its latest meeting, the GST Council discussed reducing the tax burden on key industrial metals to spur local manufacturing.',
      content: 'The Goods and Services Tax (GST) Council in its recent draft proposals has suggested a unified tax simplification for copper, aluminum, and zinc scrap imports. Currently subjected to varying slabs, a flat 12% GST structure is under consideration to aid the micro, small, and medium enterprise (MSME) recycling units.',
      source: 'Financial Express',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '5 min read',
      isTrending: false,
    ),
    NewsArticle(
      id: 'gene_2',
      title: 'Union Budget 2026: Finance Ministry Proposes Key Customs Duty Revisions',
      summary: 'Import tariffs on raw inputs for domestic steel and battery metals are slashed to support local manufacturing.',
      content: 'The Ministry of Finance has announced custom duty exemptions on critical minerals like lithium, cobalt, and nickel. This policy is designed to reduce input costs for electric vehicle manufacturers and lithium-ion battery recycling facilities in India.',
      source: 'The Hindu BusinessLine',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '4 min read',
    ),
    NewsArticle(
      id: 'gene_3',
      title: 'Tamil Nadu Green Energy and EV Infrastructure Projects Receive New Funding',
      summary: 'State government announces financial incentives to set up solar smelting and recycling plants.',
      content: 'Tamil Nadu has approved a package of incentives for green tech projects. The package includes land subsidies and low-interest credit facilities for companies setting up solar smelting units and electronic waste recycling facilities near Chennai.',
      source: 'Economic Times',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
      isTrending: true,
    ),
    NewsArticle(
      id: 'gene_4',
      title: 'India Signs Bilateral Trade Deal with UAE to Boost Bullion Imports',
      summary: 'Trade pact establishes simplified customs corridors for gold and silver imports into India.',
      content: 'India and the UAE have finalized a trade facilitation agreement that streamlines bullion imports. Under the pact, qualified domestic jewelers can import gold through the India International Bullion Exchange (IIBX) in GIFT City at reduced tariffs.',
      source: 'LiveMint',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'gene_5',
      title: 'Ministry of Mines Allocates Critical Lithium and Cobalt Exploration Blocks',
      summary: 'Auction process initiated for mineral blocks in Jammu & Kashmir and Chhattisgarh to secure supply chains.',
      content: 'The Ministry of Mines has launched the first round of auctions for critical mineral blocks. SECURING domestic lithium and cobalt resources is key to India\'s electronic and green energy self-reliance, reducing imports from China.',
      source: 'Press Trust of India (PTI)',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'gene_6',
      title: 'Metal Scrap Recycling Association Urges Major Policy Reforms on Imports',
      summary: 'Association requests government to remove import duties on metal scrap to preserve native ores.',
      content: 'The Metal Recycling Association of India (MRAI) has submitted a memorandum to the Finance Minister requesting zero duty on copper and aluminum scrap imports. They argue that secondary metal recycling uses 90% less energy than primary ore mining.',
      source: 'Business Standard',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '4 min read',
    ),
    NewsArticle(
      id: 'gene_7',
      title: 'National Steel Policy Targets 300 Million Ton Annual Capacity by 2030',
      summary: 'Ministry outlines roadmap to double steel capacity through green manufacturing incentives.',
      content: 'The Ministry of Steel has updated its strategic targets, aiming for 300 million tons of capacity. The plan emphasizes setting up scrap-based electric arc furnaces and hydrogen-smelting pilot projects to align with net-zero carbon targets.',
      source: 'Economic Times',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'gene_8',
      title: 'Infrastructure Projects Drive Massive Local Cement and Structural Metal Demand',
      summary: 'Highway and housing projects fuel heavy consumption of steel rebars and structural girders.',
      content: 'The Ministry of Road Transport and Highways reported a 14% increase in highway constructions this quarter. This surge has created strong demand for structural metals, supporting sales volumes for domestic secondary steel mills.',
      source: 'LiveMint',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
      isTrending: true,
    ),
    NewsArticle(
      id: 'gene_9',
      title: 'Climate Regulations Set Hard Targets for Coal-Fired Steel Plants in India',
      summary: 'Environment Ministry introduces carbon credit trading norms for high-emission smelting units.',
      content: 'Under new carbon regulations, traditional coal-fired blast furnaces in India must adopt carbon capturing technologies or purchase domestic green carbon credits. The policy is designed to accelerate transition to green steel production.',
      source: 'Reuters India',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '4 min read',
    ),
    NewsArticle(
      id: 'gene_10',
      title: 'India Promotes Local Processing of Critical Minerals to Secure Clean Energy Goals',
      summary: 'Financial support announced for setting up high-purity processing refineries.',
      content: 'The Ministry of Power has announced a funding scheme for domestic critical mineral processing plants. Refining raw battery materials inside India is key to manufacturing affordable domestic battery cells and solar cells.',
      source: 'NDTV Profit',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'gene_11',
      title: 'New Recycling Parks Planned in Tamil Nadu to Support Electronic Waste Recycling',
      summary: 'State cabinet approves land allocation for organized e-waste recycling industrial zones.',
      content: 'Tamil Nadu cabinet has cleared proposals to build dedicated recycling parks. The facilities will bring together informal scrap recyclers into modern, eco-friendly industrial estates equipped with advanced smelting and refining machinery.',
      source: 'The Hindu BusinessLine',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
    NewsArticle(
      id: 'gene_12',
      title: 'Customs Duty Exemptions Declared for Crucial Deep-Sea Mining Equipments',
      summary: 'Government lowers tariffs to support scientific explorations of ocean bed polymetallic nodules.',
      content: 'To support ocean exploration initiatives, the Finance Ministry has slashed import duties on deep-sea exploratory machinery. The exploration targets copper, manganese, and nickel deposits in the Indian Ocean floor.',
      source: 'Bloomberg India',
      category: 'General',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
    ),
  ];

  // News headlines database to simulate real-time breaking news additions
  final List<NewsArticle> _breakingNewsPool = [
    NewsArticle(
      id: 'breaking_1',
      title: 'BREAKING: India Gold Import Duty Slashed to Support Domestic Jewelers',
      summary: 'The government has announced a sudden reduction in the basic customs duty on gold imports to curb smuggling.',
      content: 'In a significant boost to the jewelry sector, the Government of India has reduced the basic customs duty on gold and silver to 6%. The decision, aimed at curbing smuggling and boosting legitimate bullion trades, was hailed by the India Bullion and Jewellers Association (IBJA). Retail prices are expected to drop immediately in the local markets, leading to a potential spike in demand ahead of Dhanteras and Diwali.',
      source: 'Press Trust of India (PTI)',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
      isTrending: true,
    ),
    NewsArticle(
      id: 'breaking_2',
      title: 'BREAKING: Copper Prices Hit 6-Month High on MCX Amid Supply Disruptions',
      summary: 'Copper futures spiked past ₹780 per kg as mining closures in South America squeeze global refined copper supply.',
      content: 'Copper prices on the MCX jumped 3.5% in early trading today, hitting a six-month high. The surge is attributed to severe supply disruptions at major mines in Chile and Peru, coupled with expanding manufacturing PMI indices in India and China. Indian electrical machinery manufacturers are expressing concerns over rising raw material costs, which might lead to price hikes in consumer appliances.',
      source: 'Reuters India',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
      isTrending: true,
    ),
    NewsArticle(
      id: 'breaking_3',
      title: 'BREAKING: India Manufacturing PMI Expands to 58.4 in Latest Monthly Print',
      summary: 'S&P Global India Manufacturing Purchasing Managers\' Index indicates the strongest expansion in factory activity this year.',
      content: 'India\'s manufacturing sector growth gained further momentum today, with the PMI rising to 58.4. This indicates a robust expansion in factory output and new orders. Companies reported aggressive hiring and increased raw material purchasing to meet sustained domestic and international demand. The metal fabrication and automotive sectors were primary drivers of this growth.',
      source: 'CNBC-TV18',
      category: 'Economy',
      publishedAt: DateTime.now(),
      readTime: '2 min read',
      isTrending: true,
    ),
    NewsArticle(
      id: 'breaking_4',
      title: 'BREAKING: Sovereign Gold Bonds (SGB) Series IV Subscription Opens Today',
      summary: 'The Reserve Bank of India has opened the next tranche of Sovereign Gold Bonds with an issue price of ₹6,200 per gram.',
      content: 'The RBI has opened subscription for the latest series of Sovereign Gold Bonds (SGB). The issue price has been fixed at ₹6,200 per gram of gold, with a ₹50 discount for online applicants. SGBs offer an annual interest rate of 2.5% on the initial investment amount, paid semi-annually, and the capital gains upon maturity are tax-exempt, making it the most attractive investment vehicle for retail investors.',
      source: 'NDTV Profit',
      category: 'Commodities',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
      isTrending: false,
    ),
    NewsArticle(
      id: 'breaking_5',
      title: 'BREAKING: Nifty Metal Index Surges 4% as China Announces Economic Stimulus',
      summary: 'Tata Steel, JSW Steel, and Hindalco gain up to 6% as Chinese central bank cuts rates to boost industrial demand.',
      content: 'Indian metal stocks surged today, tracking global metal price commodity gains. The rally was triggered by the People\'s Bank of China announcing a major stimulus package, including mortgage rate cuts and liquidity injections, which is expected to boost global industrial metals consumption. Local brokerages have upgraded target prices for Vedanta and Hindalco.',
      source: 'Bloomberg India',
      category: 'Markets',
      publishedAt: DateTime.now(),
      readTime: '3 min read',
      isTrending: true,
    ),
  ];

  // Localization map dictionary for the simulated news content
  final Map<String, Map<String, Map<String, String>>> _localizedArticles = localizedArticles;

  NewsArticle _translateArticle(NewsArticle article, String language) {
    if (language == 'en' || !_localizedArticles.containsKey(language)) {
      return article;
    }
    final langMap = _localizedArticles[language]!;
    if (!langMap.containsKey(article.id)) {
      // Return English title and summary but tag it with language fallback if needed
      return article; 
    }
    final trans = langMap[article.id]!;
    return article.copyWith(
      title: trans['title'] ?? article.title,
      summary: trans['summary'] ?? article.summary,
      content: trans['content'] ?? article.content,
    );
  }

  @override
  Future<List<NewsArticle>> fetchNewsArticles(String language) async {
    // Simulate slight network delay
    await Future.delayed(const Duration(milliseconds: 400));
    
    // We group articles by category from our pool
    final commodities = _allArticlesPool.where((a) => a.category == 'Commodities').toList();
    final markets = _allArticlesPool.where((a) => a.category == 'Markets').toList();
    final economy = _allArticlesPool.where((a) => a.category == 'Economy').toList();
    final general = _allArticlesPool.where((a) => a.category == 'General').toList();

    // Shuffle each category list separately to ensure dynamic changing content
    commodities.shuffle();
    markets.shuffle();
    economy.shuffle();
    general.shuffle();

    // Select exactly 10 articles from each category (meaning selecting 10 out of 12)
    final selectedCommodities = commodities.take(10).toList();
    final selectedMarkets = markets.take(10).toList();
    final selectedEconomy = economy.take(10).toList();
    final selectedGeneral = general.take(10).toList();

    // Combine them (10 * 4 = 40 items total)
    final combined = [
      ...selectedCommodities,
      ...selectedMarkets,
      ...selectedEconomy,
      ...selectedGeneral,
    ];

    // Dynamic timestamp assignment so that when refreshed, they look completely new and recently published
    final now = DateTime.now();
    for (int i = 0; i < combined.length; i++) {
      // Assign fresh timestamps spread out from 5 minutes ago to 18 hours ago
      final minutesOffset = i * 15 + (i % 3 == 0 ? 7 : 0);
      combined[i] = combined[i].copyWith(
        publishedAt: now.subtract(Duration(minutes: minutesOffset)),
      );
    }

    // Sort by publication time (newest first)
    combined.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    // Return translated versions
    return combined.map((article) => _translateArticle(article, language)).toList();
  }

  @override
  Future<NewsArticle> fetchLatestBreakingNews(String language) async {
    await Future.delayed(const Duration(milliseconds: 200));
    
    // Cycle through the breaking news pool
    final article = _breakingNewsPool[_poolIndex];
    _poolIndex = (_poolIndex + 1) % _breakingNewsPool.length;
    
    // Translate and return with a fresh timestamp
    final translated = _translateArticle(article, language);
    return translated.copyWith(
      id: 'live_breaking_${DateTime.now().millisecondsSinceEpoch}',
      publishedAt: DateTime.now(),
    );
  }
}
